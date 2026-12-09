import 'package:material_ui/material_ui.dart';
import 'package:train_away/constants/styles.dart';
import 'package:train_away/models/mis_reservas_model.dart';
import 'package:train_away/models/reserva.dart';
import 'package:train_away/utils/dates.dart';
import 'package:train_away/widgets/header.dart';

class DetalleReservaScreen extends StatefulWidget {
  const DetalleReservaScreen({
    super.key,
    required this.modelo,
    required this.id,
  });

  final MisReservasModel modelo;
  final int? id;

  @override
  State<DetalleReservaScreen> createState() => _DetalleReservaScreenState();
}

class _DetalleReservaScreenState extends State<DetalleReservaScreen> {
  late Future<Reserva?> _consulta;

  Future<Reserva?> _buscar() {
    final id = widget.id;
    if (id == null || id <= 0) return Future<Reserva?>.value(null);
    return widget.modelo.obtenerReserva(id);
  }

  @override
  void initState() {
    super.initState();
    _consulta = _buscar();
  }

  @override
  void didUpdateWidget(DetalleReservaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.id != oldWidget.id || widget.modelo != oldWidget.modelo) {
      _consulta = _buscar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const Header(),
      body: SafeArea(
        child: FutureBuilder<Reserva?>(
          future: _consulta,
          builder: (context, resultado) {
            if (resultado.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (resultado.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No se ha podido cargar la reserva.'),
                    TextButton(
                      onPressed: () => setState(() => _consulta = _buscar()),
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              );
            }
            final reserva = resultado.data;
            if (reserva == null) {
              return const Center(
                child: Text('No se ha encontrado esta reserva.'),
              );
            }
            final campos = {
              'Origen': reserva.origen,
              'Destino': reserva.destino,
              'Fecha': getDate(reserva.fechaHoraViaje),
              'Hora': getHours(reserva.fechaHoraViaje),
              'Pasajeros': reserva.numeroPasajeros.toString(),
              'Categoría': reserva.categoria,
              'Opciones de viaje': reserva.opcionesViaje.isEmpty
                  ? 'Sin opciones adicionales'
                  : reserva.opcionesViaje.join(', '),
            };
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Detalle de reserva',
                  style: estiloEtiqueta.copyWith(fontSize: 24),
                ),
                Text('Reserva n.º ${reserva.id}', style: estiloEtiqueta),
                for (final campo in campos.entries)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(campo.key, style: estiloEtiqueta),
                    subtitle: Text(campo.value),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

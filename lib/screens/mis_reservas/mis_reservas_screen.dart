import 'package:material_ui/material_ui.dart';
import 'package:train_away/constants/styles.dart';
import 'package:train_away/models/mis_reservas_model.dart';
import 'package:train_away/utils/dates.dart';
import 'package:train_away/widgets/header.dart';

class MisReservasScreen extends StatefulWidget {
  const MisReservasScreen({
    super.key,
    required this.modelo,
    required this.abrirDetalle,
  });

  final MisReservasModel modelo;
  final ValueChanged<int> abrirDetalle;

  @override
  State<MisReservasScreen> createState() => _MisReservasScreenState();
}

class _MisReservasScreenState extends State<MisReservasScreen> {
  bool _primeraCarga = true;

  @override
  void initState() {
    super.initState();
    _programarCarga();
  }

  @override
  void didUpdateWidget(MisReservasScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.modelo != oldWidget.modelo) _programarCarga();
  }

  void _programarCarga() {
    _primeraCarga = true;
    final modelo = widget.modelo;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.modelo != modelo) return;
      setState(() => _primeraCarga = false);
      if (!modelo.cargando) modelo.cargarReservas();
    });
  }

  @override
  Widget build(BuildContext context) {
    final modelo = widget.modelo;
    return Scaffold(
      appBar: const Header(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Mis reservas',
                style: estiloEtiqueta.copyWith(fontSize: 24),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: modelo,
                builder: (context, _) {
                  if (_primeraCarga || modelo.cargando) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final error = modelo.error;
                  if (error != null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error),
                          TextButton(
                            onPressed: modelo.cargarReservas,
                            child: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    );
                  }
                  final reservas = modelo.reservas;
                  if (reservas.isEmpty) {
                    return const Center(
                      child: Text('Todavía no tienes reservas.'),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: reservas.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final reserva = reservas[index];
                      final id = reserva.id;
                      return ListTile(
                        leading: const Icon(
                          Icons.train_outlined,
                          color: colorAzul,
                        ),
                        title: Text(
                          '${reserva.origen} → ${reserva.destino}',
                          style: estiloEtiqueta,
                        ),
                        subtitle: Text(
                          '${getDate(reserva.fechaHoraViaje)} · ${getHours(reserva.fechaHoraViaje)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: id == null
                            ? null
                            : () => widget.abrirDetalle(id),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

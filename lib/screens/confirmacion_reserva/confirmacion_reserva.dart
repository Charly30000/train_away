
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:train_away/constants/constants.dart';
import 'package:train_away/models/reserva.dart';
import 'package:train_away/models/reserva_model.dart';
import 'package:train_away/models/mis_reservas_model.dart';
import 'package:train_away/screens/confirmacion_reserva/widgets/dato_reserva.dart';
import 'package:train_away/screens/confirmation-dialog/confirmation-dialog.dart';
import 'package:train_away/screens/reserva_confirmada/reserva_confirmada_screen.dart';
import 'package:train_away/utils/dates.dart';
import 'package:train_away/widgets/boton_inferior.dart';
import 'package:train_away/widgets/header.dart';

class ConfirmacionReserva extends StatefulWidget {
  const ConfirmacionReserva({super.key});

  @override
  State<ConfirmacionReserva> createState() =>
      _ConfirmacionReservaState();
}

class _ConfirmacionReservaState extends State<ConfirmacionReserva> {
  bool _procesando = false;
  bool _reservaGuardada = false;

  Future<void> _mostrarDialogoConfirmacion() async {
    if (_procesando || _reservaGuardada) return;

    setState(() {
      _procesando = true;
    });

    try {
      final confirmado = await showDialog<bool>(
        context: context,
        builder: (context) => const ConfirmationDialog(
          title: 'Vas a confirmar tu reserva',
          message:
              'Una vez confirmada no podrá ser anulada. ¿Confirmas la reserva?',
        ),
      );

      if (!context.mounted) return;

      if (confirmado == true) {
        await _guardarReserva();
      } else if (confirmado == false) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } finally {
      if (mounted) {
        setState(() {
          _procesando = false;
        });
      }
    }
  }

  Future<void> _guardarReserva() async {
    final datos = context.read<ReservaModel>();
    final fechaHora = datos.fechaHoraViajeMs;

    if (fechaHora == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una fecha y hora para continuar.'),
        ),
      );
      return;
    }

    final reserva = Reserva(
      origen: datos.origen,
      destino: datos.destino,
      numeroPasajeros: datos.numeroPasajeros,
      categoria: datos.categoria,
      opcionesViaje: datos.opcionesViaje,
      fechaHoraViajeMs: fechaHora,
    );

    try {
      final id = await context
          .read<MisReservasModel>()
          .confirmarReserva(reserva);

      if (!context.mounted) return;

      _reservaGuardada = true;
      _mostrarDetalleReserva(id);
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se ha podido guardar la reserva. Inténtalo de nuevo.',
          ),
        ),
      );
    }
  }

  void _mostrarDetalleReserva(int reservaId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ReservaConfirmadaScreen(
          reservaId: reservaId,
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${dias[fecha.weekday - 1]}, ${fecha.day} de '
        '${meses[fecha.month - 1]} de ${fecha.year}';
  }

  @override
  Widget build(BuildContext context) {
    final reserva = context.watch<ReservaModel>();
    final fechaHoraMs = reserva.fechaHoraViajeMs;

    if (fechaHoraMs == null) {
      return Scaffold(
        appBar: const Header(),
        body: const Center(
          child: Text('No se ha seleccionado una fecha y hora.'),
        ),
      );
    }

    final fechaHora =
        DateTime.fromMillisecondsSinceEpoch(fechaHoraMs);

    final fechaViaje = _formatearFecha(fechaHora);

    final horaViaje =
        '${fechaHora.hour.toString().padLeft(2, '0')}:'
        '${fechaHora.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const Header(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    DatoReserva(
                      titulo: 'Origen',
                      elementos: [reserva.origen],
                    ),
                    DatoReserva(
                      titulo: 'Destino',
                      elementos: [reserva.destino],
                    ),
                    DatoReserva(
                      titulo: 'Número de pasajeros',
                      elementos: [
                        reserva.numeroPasajeros.toString(),
                      ],
                    ),
                    DatoReserva(
                      titulo: 'Categoría',
                      elementos: [reserva.categoria],
                    ),
                    DatoReserva(
                      titulo: 'Opciones de viaje',
                      elementos: reserva.opcionesViaje,
                    ),
                    DatoReserva(
                      titulo: 'Fecha del viaje',
                      elementos: [fechaViaje, horaViaje],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              child: BotonInferior(
                texto: _procesando ? 'Procesando...' : 'Confirmar',
                onPressed: _mostrarDialogoConfirmacion,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:train_away/models/reserva_model.dart';
import 'package:train_away/screens/confirmacion_reserva/confirmacion_reserva.dart';
import 'package:train_away/screens/fecha_reserva/fecha_reserva_screen.dart';
import 'package:train_away/screens/formulario_reserva/formulario_reserva.dart';
import 'package:train_away/services/preferences_service.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.preferencias});

  final PreferencesService? preferencias;

  void _mostrarFechaReserva(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => FechaReservaScreen(
          onContinuar: () => _mostrarConfirmacion(context),
        ),
      ),
    );
  }

  void _mostrarConfirmacion(BuildContext context) {
    final reserva = context.read<ReservaModel>();
    final fechaHoraViajeMs = reserva.fechaHoraViajeMs;
    if (fechaHoraViajeMs == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ConfirmacionReserva(
          origen: reserva.origen,
          destino: reserva.destino,
          numeroPasajeros: reserva.numeroPasajeros,
          categoria: reserva.categoria,
          opcionesViaje: reserva.opcionesViaje,
          fechaHoraViajeMs: fechaHoraViajeMs,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          ReservaModel()
            ..cargarUltimoTrayecto(preferencias ?? PreferencesService()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Builder(
          builder: (context) => FormularioReserva(
            onReservar: () => _mostrarFechaReserva(context),
          ),
        ),
      ),
    );
  }
}

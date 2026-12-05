import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:train_away/models/reserva_model.dart';
import 'package:train_away/models/mis_reservas_model.dart';
import 'package:train_away/services/database_service.dart';
import 'package:train_away/screens/confirmacion_reserva/confirmacion_reserva.dart';
import 'package:train_away/screens/fecha_reserva/fecha_reserva_screen.dart';
import 'package:train_away/screens/formulario_reserva/formulario_reserva.dart';
import 'package:train_away/services/preferences_service.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.preferencias, this.baseDeDatos});

  final PreferencesService? preferencias;
  final DatabaseService? baseDeDatos;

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

    if (reserva.fechaHoraViajeMs == null) return;

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const ConfirmacionReserva(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ReservaModel()
          ..cargarUltimoTrayecto(preferencias ?? PreferencesService())),
        ChangeNotifierProvider(create: (_) => MisReservasModel(
          preferencias: preferencias, baseDeDatos: baseDeDatos)),
      ],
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

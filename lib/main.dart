import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:train_away/models/mis_reservas_model.dart';
import 'package:train_away/models/reserva_model.dart';
import 'package:train_away/router/app_router.dart';
import 'package:train_away/router/rutas.dart';
import 'package:train_away/services/database_service.dart';
import 'package:train_away/services/preferences_service.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({
    super.key,
    this.preferencias,
    this.baseDeDatos,
    this.misReservasBuilder,
    this.detalleReservaBuilder,
    this.rutaInicial = Rutas.reservar,
  });

  final PreferencesService? preferencias;
  final DatabaseService? baseDeDatos;
  final WidgetBuilder? misReservasBuilder;
  final DetalleReservaBuilder? detalleReservaBuilder;
  final String rutaInicial;

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final _preferencias = widget.preferencias ?? PreferencesService();
  late final _router = crearAppRouter(
    rutaInicial: widget.rutaInicial,
    misReservasBuilder: widget.misReservasBuilder,
    detalleReservaBuilder: widget.detalleReservaBuilder,
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ReservaModel()..cargarUltimoTrayecto(_preferencias),
        ),
        ChangeNotifierProvider(
          create: (_) => MisReservasModel(
            baseDeDatos: widget.baseDeDatos,
            preferencias: _preferencias,
          ),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
      ),
    );
  }
}

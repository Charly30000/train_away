import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:train_away/models/reserva_model.dart';
import 'package:train_away/models/mis_reservas_model.dart';
import 'package:train_away/screens/mis_reservas/mis_reservas_screen.dart';
import 'package:train_away/screens/detalle_reserva/detalle_reserva_screen.dart';
import 'package:train_away/router/rutas.dart';
import 'package:train_away/screens/confirmacion_reserva/confirmacion_reserva.dart';
import 'package:train_away/screens/fecha_reserva/fecha_reserva_screen.dart';
import 'package:train_away/screens/formulario_reserva/formulario_reserva.dart';
import 'package:train_away/screens/reserva_confirmada/reserva_confirmada_screen.dart';
import 'package:train_away/widgets/header.dart';
import 'package:train_away/widgets/navegacion_inferior.dart';

typedef DetalleReservaBuilder = Widget Function(BuildContext context, int id);

GoRouter crearAppRouter({
  String rutaInicial = Rutas.reservar,
  WidgetBuilder? misReservasBuilder,
  DetalleReservaBuilder? detalleReservaBuilder,
}) {
  return GoRouter(
    initialLocation: rutaInicial,
    routes: [
      GoRoute(path: '/', redirect: (_, _) => Rutas.reservar),
      ShellRoute(
        builder: (context, state, child) => Scaffold(
          body: child,
          bottomNavigationBar: NavegacionInferior(rutaActual: state.uri.path),
        ),
        routes: [
          GoRoute(
            path: Rutas.reservar,
            builder: (context, state) =>
                FormularioReserva(onReservar: () => context.push(Rutas.fecha)),
            routes: [
              GoRoute(
                path: 'fecha',
                builder: (context, state) => FechaReservaScreen(
                  onContinuar: () => context.push(Rutas.confirmacion),
                ),
              ),
              // Se conserva la URI literal del enunciado. El push desde
              // fecha mantiene esa pantalla debajo de la confirmación.
              GoRoute(
                path: 'confirmacion',
                redirect: (context, state) =>
                    context.read<ReservaModel>().fechaHoraViaje == null
                    ? Rutas.fecha
                    : null,
                builder: (context, state) => const ConfirmacionReserva(),
              ),
            ],
          ),
          GoRoute(
            path: Rutas.reservaConfirmada,
            redirect: (context, state) =>
                _idValido(state.uri.queryParameters['id']) == null
                ? Rutas.misReservas
                : null,
            builder: (context, state) {
              final id = _idValido(state.uri.queryParameters['id'])!;
              return ReservaConfirmadaScreen(
                key: ValueKey(id),
                reservaId: id,
                onFinish: () => context.go(Rutas.reservar),
                onVerMisReservas: () => context.go(Rutas.misReservas),
              );
            },
          ),
          GoRoute(
            path: Rutas.misReservas,
            builder: (context, state) =>
                misReservasBuilder?.call(context) ??
                MisReservasScreen(
                  modelo: context.read<MisReservasModel>(),
                  abrirDetalle: (id) => context.push(Rutas.detalleReserva(id)),
                ),
            routes: [
              GoRoute(
                path: ':id',
                redirect: (context, state) =>
                    _idValido(state.pathParameters['id']) == null
                    ? Rutas.misReservas
                    : null,
                builder: (context, state) =>
                    detalleReservaBuilder?.call(
                      context,
                      _idValido(state.pathParameters['id'])!,
                    ) ??
                    DetalleReservaScreen(
                      modelo: context.read<MisReservasModel>(),
                      id: _idValido(state.pathParameters['id']),
                    ),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: const Header(),
      bottomNavigationBar: NavegacionInferior(rutaActual: state.uri.path),
      body: Center(
        child: TextButton(
          onPressed: () => context.go(Rutas.reservar),
          child: const Text('Página no encontrada. Volver a Reservar'),
        ),
      ),
    ),
  );
}

int? _idValido(String? valor) {
  final id = int.tryParse(valor ?? '');
  return id != null && id > 0 ? id : null;
}

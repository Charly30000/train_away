import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:train_away/main.dart';
import 'package:train_away/models/mis_reservas_model.dart';
import 'package:train_away/models/reserva.dart';
import 'package:train_away/models/reserva_model.dart';
import 'package:train_away/router/rutas.dart';
import 'package:train_away/screens/confirmacion_reserva/confirmacion_reserva.dart';
import 'package:train_away/screens/detalle_reserva/detalle_reserva_screen.dart';
import 'package:train_away/screens/fecha_reserva/fecha_reserva_screen.dart';
import 'package:train_away/screens/formulario_reserva/formulario_reserva.dart';
import 'package:train_away/screens/reserva_confirmada/reserva_confirmada_screen.dart';
import 'package:train_away/widgets/navegacion_inferior.dart';

import 'support/servicios_de_prueba.dart';

Future<void> _abrir(
  WidgetTester tester, {
  String ruta = Rutas.reservar,
  BaseDeDatosDePrueba? baseDeDatos,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.runAsync(() async {
    await (FontLoader('DMSans')
          ..addFont(rootBundle.load('lib/assets/tipografia/DMSans-Medium.ttf'))
          ..addFont(rootBundle.load('lib/assets/tipografia/DMSans-Bold.ttf')))
        .load();
  });
  await tester.pumpWidget(
    MainApp(
      preferencias: PreferenciasDePrueba(),
      baseDeDatos: baseDeDatos ?? BaseDeDatosDePrueba(),
      rutaInicial: ruta,
      misReservasBuilder: (_) => const _ListadoDePrueba(),
      detalleReservaBuilder: (_, id) => _DetalleDePrueba(id: id),
    ),
  );
  await tester.pumpAndSettle();
}

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(NavegacionInferior)));

Uri _uri(WidgetTester tester) =>
    _router(tester).routeInformationProvider.value.uri;

int _indiceSeleccionado(WidgetTester tester) => tester
    .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
    .currentIndex;

Future<void> _pulsar(WidgetTester tester, Finder objetivo) async {
  await tester.ensureVisible(objetivo);
  await tester.tap(objetivo);
  await tester.pumpAndSettle();
}

Future<void> _cambiarSeccion(WidgetTester tester, String nombre) => _pulsar(
  tester,
  find.descendant(
    of: find.byType(BottomNavigationBar),
    matching: find.text(nombre),
  ),
);

Reserva _reservaConId(int id) => Reserva(
  id: id,
  origen: 'Estación Norte de Madrid',
  destino: 'Estación Sur de Barcelona',
  numeroPasajeros: 2,
  categoria: '1ª Clase',
  opcionesViaje: const [],
  fechaHoraViajeMs: DateTime(2026, 12, 20, 13).millisecondsSinceEpoch,
);

void main() {
  testWidgets('La tarjeta real abre el detalle guardado', (tester) async {
    final base = BaseDeDatosDePrueba(reservasIniciales: [_reservaConId(7)]);
    await tester.pumpWidget(MainApp(
      rutaInicial: Rutas.misReservas,
      preferencias: PreferenciasDePrueba(),
      baseDeDatos: base,
    ));
    await tester.pumpAndSettle();
    await _pulsar(tester, find.text('Estación Norte de Madrid → Estación Sur de Barcelona'));
    final detalle = tester.element(find.byType(DetalleReservaScreen));
    expect(GoRouterState.of(detalle).uri.path, '/mis-reservas/7');
    expect(base.idsConsultados, contains(7));
    expect(find.text('Reserva n.º 7'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_uri(tester).path, Rutas.misReservas);
  });
  testWidgets(
    'Un enlace al detalle recupera por ID y Atrás muestra el listado',
    (tester) async {
      final baseDeDatos = BaseDeDatosDePrueba(
        reservasIniciales: [_reservaConId(7)],
      );
      await _abrir(tester, ruta: '/mis-reservas/7', baseDeDatos: baseDeDatos);

      expect(find.text('Detalle 7'), findsOneWidget);
      expect(find.text('Estación Norte de Madrid'), findsOneWidget);
      expect(baseDeDatos.idsConsultados, contains(7));
      expect(_uri(tester).path, '/mis-reservas/7');
      expect(_indiceSeleccionado(tester), 1);
      expect(_router(tester).canPop(), isTrue);
      final detalleContext = tester.element(find.byType(_DetalleDePrueba));
      expect(GoRouterState.of(detalleContext).extra, isNull);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Listado conectado'), findsOneWidget);
      expect(_uri(tester).path, Rutas.misReservas);
      expect(_indiceSeleccionado(tester), 1);

      await _pulsar(tester, find.text('Abrir reserva 7'));
      expect(find.text('Detalle 7'), findsOneWidget);
      expect(_indiceSeleccionado(tester), 1);
      expect(_router(tester).canPop(), isTrue);
    },
  );

  testWidgets('La barra permite cambiar de sección y conserva el borrador', (
    tester,
  ) async {
    await _abrir(tester);
    expect(find.byType(FormularioReserva), findsOneWidget);
    expect(_indiceSeleccionado(tester), 0);
    final contexto = tester.element(find.byType(FormularioReserva));
    contexto.read<ReservaModel>().cambiarNumeroPasajeros(3);
    await tester.pumpAndSettle();
    await _pulsar(tester, find.widgetWithText(ElevatedButton, 'Reservar'));
    expect(find.byType(FechaReservaScreen), findsOneWidget);
    expect(_indiceSeleccionado(tester), 0);

    await _cambiarSeccion(tester, 'Mis reservas');
    expect(find.text('Listado conectado'), findsOneWidget);
    expect(_indiceSeleccionado(tester), 1);
    expect(_router(tester).canPop(), isFalse);

    await _cambiarSeccion(tester, 'Reservar');
    expect(find.byType(FormularioReserva), findsOneWidget);
    expect(find.byType(FechaReservaScreen), findsNothing);
    expect(_indiceSeleccionado(tester), 0);
    expect(
      tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .value,
      3,
    );
  });

  testWidgets('Atrás cierra el diálogo y permite volver a confirmar', (
    tester,
  ) async {
    final baseDeDatos = BaseDeDatosDePrueba();
    await _abrir(tester, baseDeDatos: baseDeDatos);
    final datos = tester
        .element(find.byType(FormularioReserva))
        .read<ReservaModel>();
    datos.seleccionarFecha(DateTime(2026, 12, 20));
    datos.seleccionarHora(const TimeOfDay(hour: 13, minute: 0));
    await tester.pumpAndSettle();
    await _pulsar(tester, find.widgetWithText(ElevatedButton, 'Reservar'));
    await _pulsar(tester, find.text('Continuar'));
    await _pulsar(tester, find.text('Confirmar'));
    expect(find.byType(Dialog), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(ConfirmacionReserva), findsOneWidget);
    expect(baseDeDatos.inserciones, 0);
    expect(datos.fechaHoraViajeMs, isNotNull);

    await _pulsar(tester, find.text('Confirmar'));
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Sí'), findsOneWidget);
    expect(baseDeDatos.inserciones, 0);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ConfirmacionReserva), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Confirmar, consultar reservas y finalizar conservan el flujo', (
    tester,
  ) async {
    final baseDeDatos = BaseDeDatosDePrueba();
    await _abrir(tester, baseDeDatos: baseDeDatos);
    final datos = tester
        .element(find.byType(FormularioReserva))
        .read<ReservaModel>();
    datos.seleccionarFecha(DateTime(2026, 12, 20));
    datos.seleccionarHora(const TimeOfDay(hour: 13, minute: 0));
    await tester.pumpAndSettle();
    await _pulsar(tester, find.widgetWithText(ElevatedButton, 'Reservar'));
    await _pulsar(tester, find.text('Continuar'));
    expect(find.byType(ConfirmacionReserva), findsOneWidget);
    expect(_router(tester).canPop(), isTrue);
    await _pulsar(tester, find.text('Confirmar'));
    await _pulsar(tester, find.text('Sí'));

    expect(find.byType(ReservaConfirmadaScreen), findsOneWidget);
    expect(find.byType(ConfirmacionReserva), findsNothing);
    expect(_uri(tester).queryParameters['id'], '1');
    expect(_indiceSeleccionado(tester), 0);
    expect(_router(tester).canPop(), isFalse);
    expect(baseDeDatos.inserciones, 1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ReservaConfirmadaScreen), findsOneWidget);
    expect(find.byType(ConfirmacionReserva), findsNothing);
    expect(baseDeDatos.inserciones, 1);

    baseDeDatos.reservasGuardadas.add(_reservaConId(2));
    _router(tester).go(Rutas.reservaGuardada(2));
    await tester.pumpAndSettle();
    expect(_uri(tester).queryParameters['id'], '2');
    expect(find.text('2 pasajeros'), findsOneWidget);
    expect(find.text('1 pasajero'), findsNothing);
    expect(baseDeDatos.idsConsultados, contains(2));

    await _pulsar(tester, find.text('Ver mis reservas'));
    expect(find.text('Listado conectado'), findsOneWidget);
    expect(_uri(tester).path, Rutas.misReservas);
    expect(_indiceSeleccionado(tester), 1);

    _router(tester).go(Rutas.reservaGuardada(1));
    await tester.pumpAndSettle();
    await _pulsar(tester, find.text('Finalizar'));
    expect(find.byType(FormularioReserva), findsOneWidget);
    expect(_uri(tester).path, Rutas.reservar);
    expect(_router(tester).canPop(), isFalse);
    expect(baseDeDatos.inserciones, 1);
    expect(tester.takeException(), isNull);
  });
}

// Dobles de las pantallas pendientes de José: comprueban los contratos del
// router y Provider sin sustituir el diseño que aportará su rama.
class _ListadoDePrueba extends StatefulWidget {
  const _ListadoDePrueba();

  @override
  State<_ListadoDePrueba> createState() => _ListadoDePruebaState();
}

class _ListadoDePruebaState extends State<_ListadoDePrueba> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<MisReservasModel>().cargarReservas());
  }

  @override
  Widget build(BuildContext context) {
    final reservas = context.watch<MisReservasModel>();
    return Scaffold(
      body: Column(
        children: [
          const Text('Listado conectado'),
          for (final reserva in reservas.reservas)
            TextButton(
              onPressed: () => context.push(Rutas.detalleReserva(reserva.id!)),
              child: Text('Abrir reserva ${reserva.id}'),
            ),
        ],
      ),
    );
  }
}

class _DetalleDePrueba extends StatefulWidget {
  const _DetalleDePrueba({required this.id});

  final int id;

  @override
  State<_DetalleDePrueba> createState() => _DetalleDePruebaState();
}

class _DetalleDePruebaState extends State<_DetalleDePrueba> {
  late final _reserva = context.read<MisReservasModel>().obtenerReserva(
    widget.id,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: FutureBuilder<Reserva?>(
      future: _reserva,
      builder: (context, snapshot) => Column(
        children: [
          Text('Detalle ${widget.id}'),
          if (snapshot.data case final reserva?) Text(reserva.origen),
        ],
      ),
    ),
  );
}

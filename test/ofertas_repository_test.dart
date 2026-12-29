import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:train_away/data/repositories/ofertas_repository_remoto.dart';
import 'package:train_away/data/repositories/ofertas_repository_simulado.dart';
import 'package:train_away/data/services/ofertas_service.dart';
import 'package:train_away/models/oferta.dart';
import 'package:train_away/screens/mas_baratos/mas_baratos_view_model.dart';

const _datos = '''[
  {"fecha":"2027-02-14","origen":"MAD-N","destino":"BCN-S","precio":32.5},
  {"fecha":"2027-02-14","origen":"MAD-N","destino":"BCN-S","precio":20},
  {"fecha":"2027-02-15","origen":"MAD-N","destino":"BCN-S","precio":0},
  {"fecha":"2027-02-16","origen":"MAD-N","destino":"BCN-S","precio":25},
  {"fecha":"2027-02-14","origen":"BCN-S","destino":"MAD-N","precio":1},
  {"fecha":"2027-03-14","origen":"MAD-N","destino":"BCN-S","precio":1}
]''';

OfertasRepositoryRemoto _remoto(
  Future<http.Response> Function(http.Request) get, {
  int semilla = 1,
}) => OfertasRepositoryRemoto.conAzar(
  OfertasService.conCliente(() => MockClient(get)),
  Random(semilla),
);

// La cancelación de Stream.timeout puede completar fuera del reloj virtual.
// Damos paso a esa microtarea antes de comprobar onDone.
Future<void> _procesarCierre(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pump();
}

void main() {
  testWidgets('Un GET por búsqueda y mismos mínimos con distintos barajados', (
    tester,
  ) async {
    final peticiones = <http.Request>[];
    for (final semilla in [1, 45]) {
      final repo = _remoto((request) async {
        peticiones.add(request);
        return http.Response.bytes(utf8.encode(_datos), 200);
      }, semilla: semilla);
      final vm = MasBaratosViewModel(
        repositorio: repo,
        origenId: 'MAD-N',
        destinoId: 'BCN-S',
        mes: 2,
        anio: 2027,
      );
      await vm.iniciarBusqueda();
      await tester.pump();
      await tester.pump(const Duration(seconds: 11));
      await _procesarCierre(tester);
      expect(vm.error, isNull);
      expect(peticiones.last.method, 'GET');
      expect(
        peticiones.last.url.toString(),
        'https://mazarredos.com/cursos/train_away/ofertas.json',
      );
      expect(vm.ofertasRecibidas, 6);
      expect(vm.finalizado, isTrue);
      expect(vm.ranking.map((o) => o.precio), [20.0, 25.0]);
      vm.dispose();
    }
    expect(peticiones, hasLength(2));
  });

  testWidgets('La descarga no consume los tres segundos de silencio', (
    tester,
  ) async {
    final respuesta = Completer<http.Response>();
    var fin = false;
    _remoto((_) => respuesta.future)
        .ofertas()
        .listen((_) => fail('Lista vacía'), onDone: () => fin = true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(fin, isFalse);
    respuesta.complete(http.Response('[]', 200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 2999));
    expect(fin, isFalse);
    await tester.pump(const Duration(milliseconds: 1));
    await _procesarCierre(tester);
    expect(fin, isTrue);
  });

  testWidgets('El límite HTTP de diez segundos propaga un error', (
    tester,
  ) async {
    Object? error;
    final pendiente = Completer<http.Response>();
    _remoto((_) => pendiente.future).ofertas().listen(
      (_) => fail('Respuesta pendiente'),
      onError: (Object e) => error = e,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(error, isA<TimeoutException>());
    pendiente.complete(http.Response('[]', 200));
    await tester.pump();
  });

  test('Propaga fallos HTTP, JSON inválido y campos ausentes', () async {
    for (final (respuesta, tipo) in [
      (http.Response('Error', 503), isA<http.ClientException>()),
      (http.Response('{', 200), isA<FormatException>()),
      (http.Response('[{}]', 200), isA<FormatException>()),
    ]) {
      await expectLater(
        _remoto((_) async => respuesta).ofertas(),
        emitsError(tipo),
      );
    }
  });

  testWidgets('Simulación sin red con datos válidos y descartables', (
    tester,
  ) async {
    final recibidas = <Oferta>[];
    final repo = OfertasRepositorySimulado.paraPrueba(
      Random(1),
      DateTime(2027, 2),
    );
    var fin = false;
    repo.ofertas().listen(recibidas.add, onDone: () => fin = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 199));
    expect(recibidas, isEmpty);
    await tester.pump(const Duration(seconds: 20));
    await _procesarCierre(tester);
    expect(fin, isTrue);
    expect(recibidas.where((o) => o.fecha.day == 14), hasLength(2));
    expect(recibidas.any((o) => o.precio == 0), isTrue);
    expect(recibidas.any((o) => o.precio < 0), isTrue);
    expect(recibidas.any((o) => o.origen == 'BCN-S'), isTrue);
    expect(recibidas.any((o) => o.fecha.month == 3), isTrue);
  });

  test('Cancelar durante la descarga impide emisiones posteriores', () async {
    final pendiente = Completer<http.Response>();
    final recibidas = <Oferta>[];
    final inicio = Completer<void>();
    final sub = _remoto((_) {
      inicio.complete();
      return pendiente.future;
    }).ofertas().listen(recibidas.add);
    await inicio.future;
    await sub.cancel();
    pendiente.complete(http.Response(_datos, 200));
    await Future<void>.delayed(Duration.zero);
    expect(recibidas, isEmpty);
  });
}

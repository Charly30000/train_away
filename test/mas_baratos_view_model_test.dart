import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:train_away/data/repositories/ofertas_repository.dart';
import 'package:train_away/models/oferta.dart';
import 'package:train_away/screens/mas_baratos/mas_baratos_view_model.dart';

class _Fuente implements OfertasRepository {
  late StreamController<Oferta> actual;
  @override
  Stream<Oferta> ofertas() {
    actual = StreamController<Oferta>(sync: true);
    return actual.stream;
  }
}

Oferta _dato(
  int dia,
  double precio, {
  int mes = 2,
  int anio = 2027,
  String origen = 'MAD-N',
  String destino = 'BCN-S',
  int hora = 0,
}) => Oferta(
  fecha: DateTime(anio, mes, dia, hora),
  origen: origen,
  destino: destino,
  precio: precio,
);

void main() {
  late _Fuente fuente;
  late MasBaratosViewModel vm;

  setUp(() async {
    fuente = _Fuente();
    vm = MasBaratosViewModel(
      repositorio: fuente,
      origenId: 'MAD-N',
      destinoId: 'BCN-S',
      mes: 2,
      anio: 2027,
    );
    await vm.iniciarBusqueda();
  });

  tearDown(() async {
    if (fuente.actual.hasListener) await fuente.actual.close();
    vm.dispose();
  });

  test('Seis emisiones, dos mínimos y contador bruto del contrato', () async {
    final flujo = fuente.actual;
    expect(vm.buscando, isTrue);
    flujo.add(_dato(14, 32.5));
    expect(vm.ranking.single.precio, 32.5);
    flujo.add(_dato(14, 20, hora: 18));
    expect(vm.ranking.single.fecha, DateTime(2027, 2, 14));
    expect(vm.ranking.single.precio, 20);
    flujo.add(_dato(15, 0));
    flujo.add(_dato(16, 25));
    flujo.add(_dato(14, 1, origen: 'BCN-S', destino: 'MAD-N'));
    expect(vm.ofertasRecibidas, 5);
    flujo.add(_dato(14, 1, mes: 3));
    expect(vm.ofertasRecibidas, 6);
    expect(vm.ranking.map((o) => (o.fecha.day, o.precio)), [
      (14, 20.0),
      (16, 25.0),
    ]);
    expect(vm.finalizado, isFalse);
    await flujo.close();
    expect(vm.finalizado, isTrue);
    expect(vm.buscando, isFalse);
    expect(vm.error, isNull);
  });

  test('Top cinco inmutable, desempate y mejora desde fuera del ranking', () {
    final enviar = fuente.actual.add;
    for (final d in [6, 5, 4, 3, 2, 1]) {
      enviar(_dato(d, 15));
    }
    expect(vm.ranking.map((o) => o.fecha.day), [1, 2, 3, 4, 5]);
    final antes = vm.ranking;
    enviar(_dato(6, 16));
    enviar(_dato(7, 40));
    expect(vm.ranking, same(antes));
    expect(vm.ofertasRecibidas, 8);
    enviar(_dato(6, 5));
    expect(vm.ranking.map((o) => o.fecha.day), [6, 1, 2, 3, 4]);
    expect(() => vm.ranking.clear(), throwsUnsupportedError);
  });

  test('Descartes, año equivocado y final vacío', () async {
    for (final p in [-1.0, 0.0, double.nan, double.infinity]) {
      fuente.actual.add(_dato(5, p));
    }
    fuente.actual.add(_dato(1, 4, anio: 2028));
    fuente.actual.add(_dato(1, 4, destino: 'MAD-N'));
    await fuente.actual.close();
    expect(vm.ofertasRecibidas, 6);
    expect(vm.finalizado, isTrue);
    expect(vm.error, isNull);
    expect(vm.ranking, isEmpty);
  });

  test(
    'Error, reintento sin mínimos antiguos y cancelación al reiniciar',
    () async {
      fuente.actual.add(_dato(1, 2));
      fuente.actual.addError(TimeoutException('red'));
      await Future<void>.delayed(Duration.zero);
      expect(vm.error, isNotNull);
      expect(vm.finalizado || vm.buscando, isFalse);
      await vm.reintentar();
      expect(vm.error, isNull);
      expect(vm.ofertasRecibidas, 0);
      expect(vm.ranking, isEmpty);
      final anterior = fuente.actual;
      anterior.add(_dato(1, 40));
      expect(vm.ranking.single.precio, 40);
      await vm.reintentar();
      expect(anterior.hasListener, isFalse);
      anterior.add(_dato(2, 1));
      expect(vm.ofertasRecibidas, 0);
      await anterior.close();
    },
  );

  test('Al salir se cancela la fuente activa', () async {
    final otra = _Fuente();
    final temporal = MasBaratosViewModel(
      repositorio: otra,
      origenId: 'MAD-N',
      destinoId: 'BCN-S',
      mes: 2,
      anio: 2027,
    );
    await temporal.iniciarBusqueda();
    temporal.dispose();
    expect(otra.actual.hasListener, isFalse);
    otra.actual.add(_dato(2, 1));
    expect(temporal.ofertasRecibidas, 0);
    await otra.actual.close();
  });
}

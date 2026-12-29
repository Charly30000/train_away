import 'dart:math';

import 'package:train_away/models/oferta.dart';

import 'ofertas_repository.dart';

class OfertasRepositorySimulado implements OfertasRepository {
  OfertasRepositorySimulado() : _azar = Random(), _mes = DateTime.now();
  OfertasRepositorySimulado.paraPrueba(this._azar, this._mes);

  final Random _azar;
  final DateTime _mes;

  @override
  Stream<Oferta> ofertas() {
    Oferta viaje(
      int dia,
      double precio, {
      int offset = 0,
      bool vuelta = false,
    }) {
      return Oferta(
        fecha: DateTime(_mes.year, _mes.month + offset, dia),
        origen: vuelta ? 'BCN-S' : 'MAD-N',
        destino: vuelta ? 'MAD-N' : 'BCN-S',
        precio: precio,
      );
    }

    return emitirOfertas([
      for (var dia = 1; dia <= 7; dia++)
        viaje(dia, 10 + _azar.nextDouble() * 50),
      viaje(14, 32.5),
      viaje(14, 20),
      viaje(15, 0),
      viaje(16, -1),
      viaje(17, 1, vuelta: true),
      viaje(18, 1, offset: 1),
    ], _azar);
  }
}

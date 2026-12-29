import 'dart:async';
import 'dart:math';

import 'package:train_away/data/services/ofertas_service.dart';
import 'package:train_away/models/oferta.dart';

import 'ofertas_repository.dart';

class OfertasRepositoryRemoto implements OfertasRepository {
  OfertasRepositoryRemoto(this._servicio) : _azar = Random();
  OfertasRepositoryRemoto.conAzar(this._servicio, this._azar);

  final OfertasService _servicio;
  final Random _azar;

  @override
  Stream<Oferta> ofertas() {
    final salida = StreamController<Oferta>();
    salida.onListen = () {
      final cliente = _servicio.crearCliente();
      StreamSubscription<Oferta>? emision;
      salida.onCancel = () async {
        cliente.close();
        await emision?.cancel();
      };
      _servicio
          .descargar(cliente)
          .then(
            (datos) {
              if (!salida.hasListener) return;
              emision = emitirOfertas(datos, _azar).listen(
                salida.add,
                onError: salida.addError,
                onDone: salida.close,
              );
            },
            onError: (Object error, StackTrace traza) {
              if (!salida.hasListener) return;
              salida.addError(error, traza);
              unawaited(salida.close());
            },
          );
    };
    return salida.stream;
  }
}

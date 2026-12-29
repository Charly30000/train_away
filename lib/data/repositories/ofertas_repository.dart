import 'dart:async';
import 'dart:math';

import 'package:train_away/models/oferta.dart';

abstract class OfertasRepository {
  Stream<Oferta> ofertas();
}

// El motor deja de enviar datos sin anunciar el fin. El plazo empieza
// cuando el repositorio ya tiene la lista completa.
Stream<Oferta> emitirOfertas(List<Oferta> datos, Random azar) {
  final motor = StreamController<Oferta>();
  motor.onListen = () {
    final copia = List<Oferta>.of(datos)..shuffle(azar);
    final fuente = _emisiones(
      copia,
      azar,
    ).listen(motor.add, onError: motor.addError);
    motor.onPause = fuente.pause;
    motor.onResume = fuente.resume;
    motor.onCancel = () async {
      unawaited(motor.close());
      await fuente.cancel();
    };
  };
  return motor.stream.timeout(
    const Duration(seconds: 3),
    onTimeout: (sink) => sink.close(),
  );
}

Stream<Oferta> _emisiones(List<Oferta> datos, Random azar) async* {
  for (final oferta in datos) {
    await Future<void>.delayed(
      Duration(milliseconds: 200 + azar.nextInt(1001)),
    );
    yield oferta;
  }
}

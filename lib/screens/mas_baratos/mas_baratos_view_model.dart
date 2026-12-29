import 'dart:async';

import 'package:train_away/data/repositories/ofertas_repository.dart';
import 'package:train_away/models/oferta.dart';

import 'mas_baratos_state.dart';

class MasBaratosViewModel extends MasBaratosState {
  MasBaratosViewModel({
    required this.repositorio,
    required this.origenId,
    required this.destinoId,
    required this.mes,
    required this.anio,
  });

  final OfertasRepository repositorio;
  final String origenId;
  final String destinoId;
  final int mes;
  final int anio;

  StreamSubscription<List<Oferta>>? _suscripcion;
  int _version = 0;
  bool _cerrado = false;
  final _minimos = <DateTime, Oferta>{};

  List<Oferta> _ranking = const [];
  int _recibidas = 0;
  bool _buscando = false;
  bool _finalizado = false;
  String? _error;

  @override
  List<Oferta> get ranking => _ranking;
  @override
  int get ofertasRecibidas => _recibidas;
  @override
  bool get buscando => _buscando;
  @override
  bool get finalizado => _finalizado;
  @override
  String? get error => _error;

  bool _aceptar(Oferta o) =>
      o.origen == origenId &&
      o.destino == destinoId &&
      o.fecha.month == mes &&
      o.fecha.year == anio &&
      o.precio.isFinite &&
      o.precio > 0;

  List<Oferta> _actualizar(Oferta o) {
    final dia = DateTime(o.fecha.year, o.fecha.month, o.fecha.day);
    final anterior = _minimos[dia];
    if (anterior != null && anterior.precio <= o.precio) return _ranking;
    _minimos[dia] = Oferta(
      fecha: dia,
      origen: o.origen,
      destino: o.destino,
      precio: o.precio,
    );
    final ordenadas = _minimos.values.toList()
      ..sort((a, b) {
        final precio = a.precio.compareTo(b.precio);
        return precio != 0 ? precio : a.fecha.compareTo(b.fecha);
      });
    return List<Oferta>.unmodifiable(ordenadas.take(5));
  }

  static bool _iguales(List<Oferta> a, List<Oferta> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].fecha != b[i].fecha || a[i].precio != b[i].precio) return false;
    }
    return true;
  }

  @override
  Future<void> iniciarBusqueda() async {
    if (_cerrado) return;
    final version = ++_version;
    bool vigente() => !_cerrado && version == _version;

    void fallo(Object error) {
      if (!vigente()) return;
      _buscando = false;
      _finalizado = false;
      _error = switch (error) {
        TimeoutException() =>
          'La descarga ha tardado demasiado. Vuelve a intentarlo.',
        FormatException() =>
          'Los datos de las ofertas tienen un formato incorrecto.',
        _ => 'No se han podido cargar las ofertas. Vuelve a intentarlo.',
      };
      notifyListeners();
    }

    try {
      final previa = _suscripcion;
      _suscripcion = null;
      if (previa != null) await previa.cancel();
      if (!vigente()) return;
      _minimos.clear();
      _ranking = const [];
      _recibidas = 0;
      _error = null;
      _buscando = true;
      _finalizado = false;
      notifyListeners();
      if (!vigente()) return;

      _suscripcion = repositorio
          .ofertas()
          .where((oferta) {
            if (!vigente()) return false;
            _recibidas++;
            notifyListeners();
            return vigente() && _aceptar(oferta);
          })
          .map(_actualizar)
          .distinct(_iguales)
          .listen(
            (lista) {
              if (!vigente()) return;
              _ranking = lista;
              notifyListeners();
            },
            onError: fallo,
            cancelOnError: true,
            onDone: () {
              if (!vigente()) return;
              _buscando = false;
              _finalizado = true;
              notifyListeners();
            },
          );
    } catch (error) {
      fallo(error);
    }
  }

  @override
  Future<void> reintentar() => iniciarBusqueda();

  @override
  void dispose() {
    _cerrado = true;
    unawaited(_suscripcion?.cancel());
    super.dispose();
  }
}

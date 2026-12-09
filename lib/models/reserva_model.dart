import 'package:material_ui/material_ui.dart';
import 'package:train_away/mock/catalogo_reserva_mock.dart';
import 'package:train_away/services/preferences_service.dart';

class ReservaModel extends ChangeNotifier {
  String _origen = CatalogoReservaMock.estaciones[0];
  String _destino = CatalogoReservaMock.estaciones[2];
  int _numeroPasajeros = 1;
  String _categoria = CatalogoReservaMock.categorias.first;
  final Set<String> _opcionesViaje = {};
  DateTime? _fecha;
  DateTime? _fechaHoraViaje;
  bool _trayectoEditado = false;
  bool _disposed = false;

  String get origen => _origen;
  String get destino => _destino;
  int get numeroPasajeros => _numeroPasajeros;
  String get categoria => _categoria;
  List<String> get opcionesViaje => List.unmodifiable(
    CatalogoReservaMock.opcionesDisponibles.where(_opcionesViaje.contains),
  );
  DateTime? get fecha => _fecha;
  DateTime? get fechaHoraViaje => _fechaHoraViaje;

  TimeOfDay? get hora {
    final fechaHora = _fechaHoraViaje;
    return fechaHora == null ? null : TimeOfDay.fromDateTime(fechaHora);
  }

  Future<void> cargarUltimoTrayecto(PreferencesService preferencias) async {
    final UltimoTrayecto? trayecto;
    try {
      trayecto = await preferencias.obtenerUltimoTrayecto();
    } on Exception catch (error) {
      debugPrint('No se pudo recuperar el último trayecto: $error');
      return;
    }

    if (_disposed || _trayectoEditado || trayecto == null) return;
    if (!CatalogoReservaMock.estaciones.contains(trayecto.origen) ||
        !CatalogoReservaMock.estaciones.contains(trayecto.destino) ||
        trayecto.origen == trayecto.destino) {
      return;
    }
    if (_origen == trayecto.origen && _destino == trayecto.destino) return;
    _origen = trayecto.origen;
    _destino = trayecto.destino;
    notifyListeners();
  }

  void cambiarOrigen(String origen) {
    if (_origen == origen ||
        origen == _destino ||
        !CatalogoReservaMock.estaciones.contains(origen)) {
      return;
    }
    _trayectoEditado = true;
    _origen = origen;
    notifyListeners();
  }

  void cambiarDestino(String destino) {
    if (_destino == destino ||
        destino == _origen ||
        !CatalogoReservaMock.estaciones.contains(destino)) {
      return;
    }
    _trayectoEditado = true;
    _destino = destino;
    notifyListeners();
  }

  void cambiarNumeroPasajeros(int numeroPasajeros) {
    if (_numeroPasajeros == numeroPasajeros) return;
    _numeroPasajeros = numeroPasajeros;
    notifyListeners();
  }

  void cambiarCategoria(String categoria) {
    if (_categoria == categoria) return;
    _categoria = categoria;
    notifyListeners();
  }

  void cambiarOpcionViaje(String opcion, bool marcada) {
    final cambio = marcada
        ? _opcionesViaje.add(opcion)
        : _opcionesViaje.remove(opcion);
    if (cambio) notifyListeners();
  }

  void seleccionarFecha(DateTime fecha) {
    if (DateUtils.isSameDay(_fecha, fecha)) return;
    _fecha = DateUtils.dateOnly(fecha);
    _fechaHoraViaje = null;
    notifyListeners();
  }

  void seleccionarHora(TimeOfDay hora) {
    final fecha = _fecha;
    if (fecha == null) return;
    final fechaHora = DateTime(
      fecha.year,
      fecha.month,
      fecha.day,
      hora.hour,
      hora.minute,
    );
    if (_fechaHoraViaje == fechaHora) return;
    _fechaHoraViaje = fechaHora;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

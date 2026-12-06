import 'package:train_away/models/reserva.dart';
import 'package:train_away/services/database_service.dart';
import 'package:train_away/services/preferences_service.dart';

class BaseDeDatosDePrueba implements DatabaseService {
  BaseDeDatosDePrueba({Iterable<Reserva> reservasIniciales = const []})
    : reservasGuardadas = List.of(reservasIniciales);

  final List<Reserva> reservasGuardadas;
  final List<int> idsConsultados = [];
  int inserciones = 0;

  @override
  Future<int> insertarReserva(Reserva reserva) async {
    final id =
        reservasGuardadas.fold<int>(
          0,
          (maximo, elemento) =>
              (elemento.id ?? 0) > maximo ? elemento.id! : maximo,
        ) +
        1;
    reservasGuardadas.add(Reserva.fromMap({...reserva.toMap(), 'id': id}));
    inserciones++;
    return id;
  }

  @override
  Future<List<Reserva>> obtenerReservas() async =>
      List.of(reservasGuardadas)
        ..sort((a, b) => a.fechaHoraViajeMs.compareTo(b.fechaHoraViajeMs));

  @override
  Future<Reserva?> obtenerReserva(int id) async {
    idsConsultados.add(id);
    for (final reserva in reservasGuardadas) {
      if (reserva.id == id) return reserva;
    }
    return null;
  }
}

class PreferenciasDePrueba implements PreferencesService {
  PreferenciasDePrueba([Future<UltimoTrayecto?>? trayecto])
    : trayecto = trayecto ?? Future.value(null);

  final Future<UltimoTrayecto?> trayecto;
  UltimoTrayecto? ultimoTrayecto;

  @override
  Future<UltimoTrayecto?> obtenerUltimoTrayecto() async =>
      ultimoTrayecto ?? await trayecto;

  @override
  Future<void> guardarUltimoTrayecto(String origen, String destino) async {
    ultimoTrayecto = UltimoTrayecto(origen: origen, destino: destino);
  }
}

import 'package:shared_preferences/shared_preferences.dart';

class UltimoTrayecto {
  const UltimoTrayecto({required this.origen, required this.destino});

  final String origen;
  final String destino;
}

class PreferencesService {
  PreferencesService({SharedPreferencesAsync? preferencias})
    : _preferencias = preferencias ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferencias;

  static const _claveOrigen = 'ultimo_trayecto_origen';
  static const _claveDestino = 'ultimo_trayecto_destino';

  Future<void> guardarUltimoTrayecto(String origen, String destino) async {
    await _preferencias.setString(_claveOrigen, origen);
    await _preferencias.setString(_claveDestino, destino);
  }

  Future<UltimoTrayecto?> obtenerUltimoTrayecto() async {
    final origen = await _preferencias.getString(_claveOrigen);
    final destino = await _preferencias.getString(_claveDestino);
    if (origen == null || destino == null) return null;
    return UltimoTrayecto(origen: origen, destino: destino);
  }
}
import 'package:flutter/foundation.dart';
import 'package:train_away/models/reserva.dart';
import 'package:train_away/services/database_service.dart';
import 'package:train_away/services/preferences_service.dart';

class MisReservasModel extends ChangeNotifier {
  MisReservasModel({
    DatabaseService? baseDeDatos,
    PreferencesService? preferencias,
  }) : _baseDeDatos = baseDeDatos ?? DatabaseService.instance,
       _preferencias = preferencias ?? PreferencesService();

  final DatabaseService _baseDeDatos;
  final PreferencesService _preferencias;

  List<Reserva> _reservas = [];
  bool _cargando = false;
  String? _error;

  List<Reserva> get reservas => List.unmodifiable(_reservas);
  bool get cargando => _cargando;
  String? get error => _error;
  bool get estaVacia => !_cargando && _error == null && _reservas.isEmpty;

  Future<void> cargarReservas() async {
    _cargando = true;
    _error = null;
    notifyListeners();
    try {
      _reservas = await _baseDeDatos.obtenerReservas();
    } catch (e) {
      debugPrint('Error al cargar las reservas: $e');
      _error = 'No se han podido cargar las reservas.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<int> confirmarReserva(Reserva reserva) async {
    final id = await _baseDeDatos.insertarReserva(reserva);
    try {
      await _preferencias.guardarUltimoTrayecto(
        reserva.origen,
        reserva.destino,
      );
    } catch (e) {
      // La reserva ya está guardada: no debe ofrecerse repetir la inserción.
      debugPrint('No se ha podido recordar el último trayecto: $e');
    }
    await cargarReservas();
    return id;
  }

  Future<Reserva?> obtenerReserva(int id) => _baseDeDatos.obtenerReserva(id);
}

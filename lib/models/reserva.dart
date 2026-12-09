import 'dart:convert';

class Reserva {
  Reserva({
    this.id,
    required this.origen,
    required this.destino,
    required this.numeroPasajeros,
    required this.categoria,
    required this.opcionesViaje,
    required DateTime fechaHoraViaje,
  }) : fechaHoraViaje = fechaHoraViaje.toLocal();

  final int? id;
  final String origen;
  final String destino;
  final int numeroPasajeros;
  final String categoria;
  final List<String> opcionesViaje;
  final DateTime fechaHoraViaje;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'origen': origen,
      'destino': destino,
      'numero_pasajeros': numeroPasajeros,
      'categoria': categoria,
      'opciones_viaje': jsonEncode(opcionesViaje),
      // ISO local sin convertir a UTC: se conserva la hora de salida del tren.
      'fecha_hora_viaje': fechaHoraViaje.toIso8601String(),
    };
  }

  factory Reserva.fromMap(Map<String, Object?> fila) {
    return Reserva(
      id: fila['id'] as int,
      origen: fila['origen'] as String,
      destino: fila['destino'] as String,
      numeroPasajeros: fila['numero_pasajeros'] as int,
      categoria: fila['categoria'] as String,
      opcionesViaje: List<String>.from(
        jsonDecode(fila['opciones_viaje'] as String) as List,
      ),
      fechaHoraViaje: DateTime.parse(fila['fecha_hora_viaje'] as String),
    );
  }
}

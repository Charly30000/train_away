abstract final class Rutas {
  static const reservar = '/reservar';
  static const fecha = '/reservar/fecha';
  static const confirmacion = '/reservar/confirmacion';
  static const reservaConfirmada = '/reserva-confirmada';
  static const misReservas = '/mis-reservas';

  static String detalleReserva(int id) => '$misReservas/$id';

  static String reservaGuardada(int id) =>
      Uri(path: reservaConfirmada, queryParameters: {'id': '$id'}).toString();
}

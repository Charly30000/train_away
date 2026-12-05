abstract final class CatalogoReservaMock {
  static const estaciones = [
    'Estación Norte de Madrid',
    'Estación Sur de Madrid',
    'Estación Sur de Barcelona',
    'Estación Central de Valencia',
    'Estación de Sevilla',
  ];
  static const categorias = ['1ª Clase', '2ª Clase'];
  static const maxPasajeros = 8;

  static const opcionEquipaje = 'Con equipaje';
  static const opcionRestaurante = 'Con servicio de restaurante';
  static const opcionCocheCama = 'Coche cama';
  static const opcionesDisponibles = [
    opcionEquipaje,
    opcionRestaurante,
    opcionCocheCama,
  ];
}

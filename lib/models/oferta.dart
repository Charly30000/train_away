class Oferta {
  const Oferta({
    required this.fecha,
    required this.origen,
    required this.destino,
    required this.precio,
  });
  final DateTime fecha;
  final String origen;
  final String destino;
  final double precio;

  factory Oferta.fromJson(Map<String, dynamic> json) => Oferta(
    fecha: DateTime.parse(json['fecha'] as String),
    origen: json['origen'] as String,
    destino: json['destino'] as String,
    precio: (json['precio'] as num).toDouble(),
  );
}

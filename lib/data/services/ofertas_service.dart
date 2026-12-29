import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:train_away/models/oferta.dart';

class OfertasService {
  OfertasService() : crearCliente = http.Client.new;
  OfertasService.conCliente(this.crearCliente);

  final http.Client Function() crearCliente;
  static final _url = Uri.parse(
    'https://mazarredos.com/cursos/train_away/ofertas.json',
  );

  Future<List<Oferta>> descargar(http.Client cliente) async {
    final respuesta = await cliente
        .get(_url)
        .timeout(const Duration(seconds: 10));
    if (respuesta.statusCode != 200) {
      throw http.ClientException('Error HTTP ${respuesta.statusCode}', _url);
    }
    final datos = jsonDecode(utf8.decode(respuesta.bodyBytes));
    final filas = datos is Map ? datos['ofertas'] : datos;
    if (filas is! List) {
      throw const FormatException('Se esperaba una lista de ofertas.');
    }
    try {
      return [
        for (final fila in filas) Oferta.fromJson(fila as Map<String, dynamic>),
      ];
    } on TypeError {
      throw const FormatException('Campos de oferta incorrectos.');
    }
  }
}

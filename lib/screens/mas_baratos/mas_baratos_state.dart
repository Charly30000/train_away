import 'package:flutter/foundation.dart';
import 'package:train_away/models/oferta.dart';

abstract class MasBaratosState extends ChangeNotifier {
  List<Oferta> get ranking;
  int get ofertasRecibidas;
  bool get buscando;
  bool get finalizado;
  String? get error;
  Future<void> iniciarBusqueda();
  Future<void> reintentar();
}

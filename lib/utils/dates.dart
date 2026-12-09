import 'package:train_away/constants/constants.dart';

String getDate(DateTime dt) {
  final String dia = dt.day.toString().padLeft(2, '0');
  final String mes = mesesAbreviados[dt.month - 1];
  return '$dia $mes ${dt.year}'; // Ejemplo: '20 nov 2026'
}

String getHours(DateTime dt) {
  final String hora = dt.hour.toString().padLeft(2, '0');
  final String minuto = dt.minute.toString().padLeft(2, '0');
  return '$hora:$minuto'; // Ejemplo: '09:30'
}

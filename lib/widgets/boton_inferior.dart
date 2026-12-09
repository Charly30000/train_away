import 'package:material_ui/material_ui.dart';
import 'package:train_away/constants/styles.dart';

class BotonInferior extends StatelessWidget {
  const BotonInferior({
    super.key,
    required this.texto,
    required this.onPressed,
    this.altura = 42,
    this.estilo,
  });

  final String texto;
  final VoidCallback? onPressed;
  final double altura;
  final ButtonStyle? estilo;

  @override
  Widget build(BuildContext context) {
    final estiloBase = ElevatedButton.styleFrom(
      backgroundColor: colorAzul,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    );

    return SizedBox(
      height: altura,
      child: ElevatedButton(
        onPressed: onPressed,
        style: estilo?.merge(estiloBase) ?? estiloBase,
        child: Text(texto),
      ),
    );
  }
}

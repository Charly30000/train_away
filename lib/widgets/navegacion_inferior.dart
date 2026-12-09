import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:train_away/constants/styles.dart';
import 'package:train_away/router/rutas.dart';

class NavegacionInferior extends StatelessWidget {
  const NavegacionInferior({super.key, required this.rutaActual});

  final String rutaActual;

  @override
  Widget build(BuildContext context) {
    final esMisReservas =
        rutaActual == Rutas.misReservas ||
        rutaActual.startsWith('${Rutas.misReservas}/');

    return BottomNavigationBar(
      currentIndex: esMisReservas ? 1 : 0,
      backgroundColor: Colors.white,
      selectedItemColor: colorAzul,
      unselectedItemColor: const Color(0xFF586D79),
      type: BottomNavigationBarType.fixed,
      onTap: (indice) =>
          context.go(indice == 0 ? Rutas.reservar : Rutas.misReservas),
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.train_outlined),
          label: 'Reservar',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.confirmation_number_outlined),
          label: 'Mis reservas',
        ),
      ],
    );
  }
}

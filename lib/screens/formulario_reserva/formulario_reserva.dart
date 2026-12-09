import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:train_away/constants/styles.dart';
import 'package:train_away/mock/catalogo_reserva_mock.dart';
import 'package:train_away/models/reserva_model.dart';
import 'package:train_away/widgets/boton_inferior.dart';
import 'package:train_away/widgets/header.dart';

const _estiloValor = TextStyle(
  fontFamily: 'DMSans',
  color: colorAzul,
  fontSize: 18,
  fontWeight: FontWeight.w700,
  height: 1.2,
);

class FormularioReserva extends StatelessWidget {
  const FormularioReserva({super.key, required this.onReservar});

  final VoidCallback onReservar;

  @override
  Widget build(BuildContext context) {
    final reserva = context.watch<ReservaModel>();
    final opcionesViaje = reserva.opcionesViaje;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const Header(),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(15, 20, 15, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 50,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 18,
                      children: [
                        _Campo(
                          etiqueta: 'Origen',
                          desplegable: _Desplegable<String>(
                            valor: reserva.origen,
                            opciones: CatalogoReservaMock.estaciones
                                .where(
                                  (estacion) => estacion != reserva.destino,
                                )
                                .toList(),
                            texto: (estacion) => estacion,
                            onChanged: (valor) => context
                                .read<ReservaModel>()
                                .cambiarOrigen(valor),
                          ),
                        ),
                        _Campo(
                          etiqueta: 'Destino',
                          desplegable: _Desplegable<String>(
                            valor: reserva.destino,
                            opciones: CatalogoReservaMock.estaciones
                                .where((estacion) => estacion != reserva.origen)
                                .toList(),
                            texto: (estacion) => estacion,
                            onChanged: (valor) => context
                                .read<ReservaModel>()
                                .cambiarDestino(valor),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 32,
                      children: [
                        Expanded(
                          child: _Campo(
                            etiqueta: 'Pasajeros',
                            desplegable: _Desplegable<int>(
                              valor: reserva.numeroPasajeros,
                              opciones: List.generate(
                                CatalogoReservaMock.maxPasajeros,
                                (indice) => indice + 1,
                              ),
                              texto: (numero) => '$numero',
                              onChanged: (valor) => context
                                  .read<ReservaModel>()
                                  .cambiarNumeroPasajeros(valor),
                            ),
                          ),
                        ),
                        Expanded(
                          child: _Campo(
                            etiqueta: 'Categoría',
                            desplegable: _Desplegable<String>(
                              valor: reserva.categoria,
                              opciones: CatalogoReservaMock.categorias,
                              texto: (categoria) => categoria,
                              onChanged: (valor) => context
                                  .read<ReservaModel>()
                                  .cambiarCategoria(valor),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Opciones de viaje', style: _estiloValor),
                        const SizedBox(height: 17),
                        Padding(
                          padding: const EdgeInsets.only(left: 7),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 14,
                            children: [
                              for (final opcion
                                  in CatalogoReservaMock.opcionesDisponibles)
                                _Casilla(
                                  texto: opcion,
                                  marcada: opcionesViaje.contains(opcion),
                                  onChanged: (valor) => context
                                      .read<ReservaModel>()
                                      .cambiarOpcionViaje(opcion, valor),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: colorBordeBotonera)),
              ),
              child: Center(
                child: SizedBox(
                  width: 192,
                  child: BotonInferior(
                    texto: 'Reservar',
                    onPressed: onReservar,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Campo extends StatelessWidget {
  const _Campo({required this.etiqueta, required this.desplegable});

  final String etiqueta;
  final Widget desplegable;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text(etiqueta, style: estiloEtiqueta),
        desplegable,
      ],
    );
  }
}

class _Desplegable<T> extends StatelessWidget {
  const _Desplegable({
    required this.valor,
    required this.opciones,
    required this.texto,
    required this.onChanged,
  });

  final T valor;
  final List<T> opciones;
  final String Function(T opcion) texto;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: colorAzul, width: 3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: valor,
          isExpanded: true,
          isDense: true,
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(10),
          style: _estiloValor,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          iconEnabledColor: colorAzul,
          iconSize: 28,
          items: [
            for (final opcion in opciones)
              DropdownMenuItem<T>(
                value: opcion,
                child: Text(
                  texto(opcion),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (seleccion) {
            if (seleccion != null) onChanged(seleccion);
          },
        ),
      ),
    );
  }
}

class _Casilla extends StatelessWidget {
  const _Casilla({
    required this.texto,
    required this.marcada,
    required this.onChanged,
  });

  final String texto;
  final bool marcada;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: marcada,
      child: InkWell(
        onTap: () => onChanged(!marcada),
        borderRadius: BorderRadius.circular(6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: marcada ? colorAzul : Colors.white,
                border: Border.all(color: colorAzul, width: 3),
                borderRadius: BorderRadius.circular(6),
              ),
              child: marcada
                  ? const Icon(Icons.check, size: 12, color: Colors.white)
                  : null,
            ),
            Text(texto, style: estiloEtiqueta),
          ],
        ),
      ),
    );
  }
}

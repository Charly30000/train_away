# Mis reservas · Integración y revisión

Las pantallas reciben la instancia compartida de `MisReservasModel` que registra el equipo con Provider. El listado escucha el modelo, que también se actualiza al confirmar una reserva. El detalle consulta una reserva por su ID y conserva esa consulta durante los redibujados. Así se puede abrir directamente una URL de detalle, incluso con el listado sin cargar.

## Conexión con el router

Registrar esta ruta en el mismo `ShellRoute` que la sección Reservar, bajo el proveedor compartido de `MisReservasModel`. El parámetro hijo es relativo al listado.

```dart
GoRoute(
  path: '/mis-reservas',
  builder: (context, state) => MisReservasScreen(
    modelo: context.read<MisReservasModel>(),
    abrirDetalle: (id) => context.push('/mis-reservas/$id'),
  ),
  routes: [
    GoRoute(
      path: ':id',
      builder: (context, state) => DetalleReservaScreen(
        modelo: context.read<MisReservasModel>(),
        id: int.tryParse(state.pathParameters['id'] ?? ''),
      ),
    ),
  ],
)
```

La barra inferior abre la sección con `go('/mis-reservas')`. Usar `push` al tocar una tarjeta permite volver al listado con el botón atrás. Ambas rutas corresponden a la pestaña «Mis reservas».

## Pruebas de aceptación pendientes en Android

| Acción | Resultado esperado |
|---|---|
| Abrir el historial en una instalación limpia | Aparece «Todavía no tienes reservas». |
| Cancelar en el diálogo de confirmación | Se vuelve al formulario con los datos anteriores y el historial sigue vacío. |
| Confirmar dos viajes con datos distintos | Aparecen dos tarjetas con sus trayectos, fechas y horas. |
| Abrir la segunda tarjeta | El ID, trayecto, fecha, hora, pasajeros, categoría y opciones corresponden al segundo viaje. |
| Pulsar atrás en el detalle | Se vuelve al historial y «Mis reservas» sigue seleccionada. |
| Cerrar por completo la app y volver a abrirla | Los viajes siguen en el historial y el formulario recuerda el último trayecto. |
| Abrir el detalle con un ID inexistente o no numérico | Se muestra «No se ha encontrado esta reserva». |

Para el PDF, capturar el historial vacío, el listado con ambos viajes y el detalle del segundo. Añadir los resultados reales de las pruebas, el mapa definitivo de rutas y las justificaciones del equipo sobre estado y persistencia. Para el ZIP, partir del proyecto integrado y comprobar que se ejecuta tras extraerlo en otra carpeta.

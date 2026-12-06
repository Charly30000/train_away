# Train Away · Borrador de memoria del grupo

## Reserva en curso

El formulario y la selección de fecha observan el mismo `ReservaModel` mediante Provider. El modelo conserva estaciones, categoría, número de pasajeros, opciones y fecha y hora mientras el usuario avanza o retrocede. El catálogo del formulario se encuentra en `lib/mock/catalogo_reserva_mock.dart`. Estados de interacción como el bloqueo del botón mientras se guarda una reserva son locales a la pantalla de confirmación.

## Confirmación y almacenamiento

La respuesta del diálogo decide el siguiente paso. «No» devuelve al formulario conservando los valores. «Sí» construye una reserva y llama a `MisReservasModel.confirmarReserva`. SQLite almacena los viajes completos y permite consultar varias reservas y buscar una por su ID. Las preferencias guardan el último origen y destino, dos valores que el formulario recupera al abrir la aplicación. La pantalla de éxito recibe el ID y consulta la reserva guardada.

## Historial y navegación

El listado y el detalle se describen en [la guía de Mis reservas](actividad3-mis-reservas.md). El listado observa el modelo compartido para reflejar nuevas confirmaciones. El detalle consulta por ID para abrir el viaje correcto incluso al acceder directamente a su ruta.

El router de Tadeo agrupa las pantallas en una ShellRoute con barra inferior. Desde /reservar se apilan /reservar/fecha y /reservar/confirmacion con push para poder retroceder. La confirmación guardada abre /reserva-confirmada con el ID en la consulta. El botón «Ver mis reservas» cambia de sección con go a /mis-reservas. Cada tarjeta abre /mis-reservas/:id con push y el botón atrás devuelve al listado.

## Validación antes de entregar

Incorporar las aportaciones originales de los integrantes y las capturas reales de las pantallas nuevas o modificadas. Registrar dispositivo y resultados de las pruebas de confirmación, cancelación, historial vacío, detalle, navegación atrás y persistencia tras reiniciar. Ejecutar también el proyecto desde una copia extraída del ZIP antes de entregar.

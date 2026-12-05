# Train Away · Borrador de memoria del grupo

## Reserva en curso

El formulario y la selección de fecha observan el mismo `ReservaModel` mediante Provider. El modelo conserva estaciones, categoría, número de pasajeros, opciones y fecha y hora mientras el usuario avanza o retrocede. El catálogo del formulario se encuentra en `lib/mock/catalogo_reserva_mock.dart`. Estados de interacción como el bloqueo del botón mientras se guarda una reserva son locales a la pantalla de confirmación.

## Confirmación y almacenamiento

La respuesta del diálogo decide el siguiente paso. «No» devuelve al formulario conservando los valores. «Sí» construye una reserva y llama a `MisReservasModel.confirmarReserva`. SQLite almacena los viajes completos y permite consultar varias reservas y buscar una por su ID. Las preferencias guardan el último origen y destino, dos valores que el formulario recupera al abrir la aplicación. La pantalla de éxito recibe el ID y consulta la reserva guardada.

## Historial y navegación

El listado y el detalle se describen en [la guía de Mis reservas](actividad3-mis-reservas.md). El listado observa el modelo compartido para reflejar nuevas confirmaciones. El detalle consulta por ID para abrir el viaje correcto incluso al acceder directamente a su ruta.

Queda integrar la navegación de Tadeo y documentar el mapa definitivo. El recorrido previsto es formulario → fecha → confirmación → éxito. La sección de historial tiene una ruta de listado y otra hija de detalle. La barra inferior debe mantenerse en ambas secciones. El botón «Ver mis reservas» debe abrir el listado desde la pantalla de éxito.

## Validación antes de entregar

Incorporar las aportaciones originales de los integrantes y las capturas reales de las pantallas nuevas o modificadas. Registrar dispositivo y resultados de las pruebas de confirmación, cancelación, historial vacío, detalle, navegación atrás y persistencia tras reiniciar. Ejecutar también el proyecto desde una copia extraída del ZIP antes de entregar.

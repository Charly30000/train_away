# Train Away · Actividad 4
## Búsqueda de los cinco días más baratos

La búsqueda recibe los identificadores de origen y destino, el mes y el año que muestra el calendario. Mientras llegan los datos, la pantalla puede mostrar el número total de ofertas recibidas y hasta cinco fechas distintas con su precio mínimo por persona.

### De la descarga a la pantalla

El servicio realiza una petición GET por búsqueda a [ofertas.json](https://mazarredos.com/cursos/train_away/ofertas.json). Exige HTTP 200, decodifica los bytes en UTF-8 y procesa la lista JSON. Admite también una lista bajo la clave ofertas. Oferta.fromJson convierte el precio desde num para admitir enteros y decimales. El cliente pertenece a cada búsqueda y se cierra al finalizar o cancelar su suscripción.

El repositorio remoto baraja una copia de la lista. El simulado permite trabajar sin conexión con los identificadores MAD-N y BCN-S del ejemplo. Genera datos del mes actual, un trayecto inverso, otro mes, precios inválidos y fechas repetidas. Ambos usan async* y yield para emitir una oferta cada 200 a 1200 ms. El repositorio conserva todas las emisiones para que el contador refleje la actividad del motor.

La red tiene un límite de diez segundos. Tras la descarga, timeout cierra el flujo después de tres segundos sin emisiones. El motor queda en silencio al agotar la lista. Una oferta descartada también reinicia este plazo, porque el temporizador actúa antes del filtro. Así, una descarga lenta y una búsqueda terminada sin coincidencias tienen estados distintos.

### Cómo se calcula el ranking

1. El ViewModel incrementa el contador antes de filtrar. El operador where exige coincidencia de origen, destino, mes y año, además de un precio positivo y finito.
2. El operador map elimina la hora y actualiza un mapa de mínimos por día. Conservar todas las fechas permite que una oferta posterior mejore un día que estaba fuera de los cinco primeros.
3. Los mínimos se ordenan por precio ascendente y, en caso de empate, por fecha. Con take(5) se crea una lista inmutable. El resultado final es independiente del orden de llegada.
4. El operador distinct compara fechas y precios del ranking completo. Aunque el ranking siga igual, el usuario ve avanzar el contador.

### Estado compartido y estado local

| Dato | Alcance | Motivo |
| --- | --- | --- |
| Origen y destino | Compartidos en ReservaModel | El formulario y la búsqueda deben usar las mismas estaciones. La vista recibe los nombres y el motor filtra por identificador. |
| Mes y año | Parámetros de la búsqueda | Se toma el mes visible cuando se abre la pantalla. |
| Contador, ranking, búsqueda activa, fin y error | Locales en MasBaratosViewModel | Cada búsqueda empieza de cero. Las filas parciales pueden seleccionarse mientras llegan más ofertas. |
| Mínimos diarios y suscripción | Privados del ViewModel | Al reintentar se descartan los datos anteriores. Al salir se cancela la escucha. |
| Día elegido | Resultado de la ruta | El calendario recibe la fecha seleccionada. Volver sin seleccionar conserva el borrador. |

### Finalización, errores y reintento

Al comenzar, la búsqueda está activa aunque la lista siga vacía. Al terminar el flujo, finalizado indica que el resultado es definitivo. Un error de red, de formato o de tiempo de espera detiene la búsqueda y muestra un mensaje con la posibilidad de reintentar. El reintento cancela la suscripción anterior y restablece mínimos, contador y error. Al salir, dispose cancela la suscripción. Una versión por búsqueda evita que respuestas antiguas modifiquen la nueva.

### Pruebas independientes

Para el trayecto MAD-N a BCN-S de febrero de 2027, los 32,50 € del día 14 se sustituyen por 20 €. El precio cero del día 15 se descarta. El día 16 entra con 25 €. Las dos ofertas restantes corresponden al trayecto inverso y a marzo. El resultado esperado tras el silencio es un contador de seis y dos fechas, el 14 por 20 € y el 16 por 25 €.

Las pruebas usan un cliente HTTP simulado, un reloj virtual y flujos controlados. Cubren además empates, mejoras no consecutivas, límites de cinco fechas, precios no finitos, año distinto, vacío, fallos de HTTP y JSON, cancelación y reintento.

Con Flutter 3.50.2 y la dependencia http instalada, ejecutar desde la raíz del proyecto:

~~~sh
flutter test test/ofertas_repository_test.dart test/mas_baratos_view_model_test.dart
~~~

### Contraste con los datos del servidor

El 29 de diciembre de 2026 se descargaron 166 ofertas. El catálogo incluye seis estaciones. Las ofertas corresponden a Madrid Norte–Barcelona Sur, Barcelona Sur–Madrid Norte y Madrid Norte–Valencia Central. Cada entrada contiene fecha, origen, destino y precio. La aplicación cuenta las 166 emisiones, incluidas las que descarta.

Para MAD-N a BCN-S en febrero de 2027, la respuesta contenía 23 registros de ese trayecto y mes. Tras agrupar por día, el resultado de referencia fue el siguiente.

| Posición | Fecha | Precio por persona |
| --- | --- | ---: |
| 1 | 1 de febrero | 22,33 € |
| 2 | 18 de febrero | 28,00 € |
| 3 | 27 de febrero | 31,49 € |
| 4 | 21 de febrero | 44,43 € |
| 5 | 15 de febrero | 44,77 € |

Para comprobar el estado vacío en la integración se puede elegir un trayecto del catálogo sin ofertas en la descarga, como Sevilla Este–Zaragoza Centro. La pantalla debe esperar al final antes de mostrar la lista vacía. Conviene guardar una captura de ese estado y otra del ranking parcial para la memoria conjunta.

### Evidencias de la prueba individual

Entorno de prueba del 29 de diciembre de 2026: Flutter 3.50.2, Dart 3.14.2 y dependencia local http 1.7.0. La base de trabajo fue develop en 9052935. Para reproducir las pruebas antes de la integración, ejecutar `flutter pub add http` localmente. La persona 5 aporta los archivos de dependencias en su rama.

| Verificación | Resultado |
| --- | --- |
| Servicio y repositorios | 6 pruebas superadas, con cliente HTTP controlado y sin depender de la red. |
| ViewModel | 5 pruebas superadas, incluidos descartes, mínimos, desempate, cancelación y reintento. |
| Proyecto completo | 22 pruebas superadas, incluidas las 11 anteriores del proyecto. |
| Comprobación adicional con la descarga del servidor | El cliente de prueba reprodujo los bytes descargados. El motor contó 166 ofertas y devolvió las cinco fechas y precios de la tabla. |
| Cierre por silencio | La prueba con reloj simulado comprobó que la lista vacía seguía activa a los 2.999 ms y finalizaba al llegar a los 3.000 ms. |

La prueba adicional se ejecutó por separado para que futuros cambios del servidor no alteren las pruebas del repositorio. La comprobación visual en Android corresponde a la reunión de integración.

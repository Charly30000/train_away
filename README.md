# Train Away

Aplicación Flutter para reservar billetes de tren. Permite seleccionar los datos del viaje, confirmar la reserva y consultar las reservas guardadas y su detalle. Utiliza Provider para compartir el estado, go_router para la navegación, SQLite para las reservas y SharedPreferences para recordar el último trayecto.

## Entorno

- Flutter **3.50.2 estable**, que incluye Dart **3.14.2**.
- Android SDK configurado y un emulador Android o dispositivo físico con depuración habilitada.

La versión de Flutter queda fijada en `.fvmrc` y en los flujos de GitHub Actions.

## Ejecutar en Android

Arranca el emulador o conecta el dispositivo. Desde la carpeta del proyecto que contiene `pubspec.yaml`:

```sh
flutter --version
flutter doctor
flutter pub get
flutter devices
```

Ejecuta la aplicación indicando el identificador Android mostrado por `flutter devices`. Por ejemplo:

```sh
flutter run -d emulator-5554
```

Sustituye `emulator-5554` si tu dispositivo tiene otro identificador.

El guardado y la recuperación de reservas deben comprobarse en Android: el almacenamiento SQLite utilizado mediante `sqflite` no está disponible en Flutter web. Chrome permite revisar la interfaz y la navegación, pero no comprobar la persistencia de esta aplicación.

## Pruebas y análisis

```sh
flutter analyze
flutter test
```

Para comprobar la persistencia en Android, confirma una reserva, abre su detalle, fuerza la detención de la aplicación y vuelve a abrirla. La reserva debe seguir disponible y el formulario debe recuperar el último origen y destino confirmados.

## FVM (opcional)

Si utilizas FVM, selecciona la versión del proyecto:

```sh
fvm use 3.50.2
fvm flutter --version
fvm flutter pub get
```

Los demás comandos pueden ejecutarse con `fvm flutter` en lugar de `flutter`.

## Configuración en Windows

En VS Code, selecciona Flutter 3.50.2 mediante «Flutter: Change SDK» o en tu configuración local del espacio de trabajo. Utiliza la ruta real de la instalación del SDK, sin tildes ni caracteres especiales. Si la carpeta del proyecto contiene esos caracteres, evita ejecutar Flutter mediante el enlace `.fvm/flutter_sdk`: el compilador de efectos gráficos puede fallar al resolver sus archivos.

Si `flutter pub get` indica que necesita soporte de enlaces simbólicos, habilita el Modo de desarrollador de Windows y repite el comando.

## Dispositivo físico por WiFi (opcional)

- El ordenador y el dispositivo deben estar conectados a la misma red WiFi.
- Conecta el dispositivo por USB y habilita la depuración USB.
- Habilita ADB sobre TCP/IP:

```sh
adb tcpip 5555
```

- Obtén la IP del dispositivo Android:

```sh
adb shell ip route
```

- Conecta por WiFi sustituyendo la IP de ejemplo por la del dispositivo:

```sh
adb connect 192.168.1.42:5555
```

- Comprueba el identificador con `flutter devices` y ejecuta la aplicación con `flutter run -d IDENTIFICADOR_ANDROID`.

# train_away

A new Flutter project.

## Versión de Flutter

El proyecto utiliza Flutter **3.50.2 estable**, que incluye Dart **3.14.2**. La versión queda fijada en `.fvmrc` y en los flujos de GitHub Actions.

Si utilizas FVM, prepara el proyecto desde su carpeta raíz.

```sh
fvm use 3.50.2
fvm flutter --version
fvm flutter pub get
```

En VS Code, selecciona Flutter 3.50.2 mediante «Flutter: Change SDK» o en tu archivo local `.code-workspace`. En Windows, utiliza la ruta real de la instalación del SDK, sin tildes ni caracteres especiales. Si la carpeta del proyecto contiene esos caracteres, evita ejecutar Flutter mediante el enlace `.fvm/flutter_sdk`: el compilador de efectos gráficos puede fallar al resolver sus archivos. Con una instalación manual, ejecuta `flutter --version`, `flutter pub get` y `flutter run -d chrome` desde una terminal que utilice el SDK seleccionado.

```sh
fvm flutter analyze
fvm flutter test
```


# Iniciar modo dev en dispositivo fisico mediante wifi

- Conecta el dispositivo por USB (solo una vez)
- Habilita ADB sobre TCP/IP
```
adb tcpip 5555
```
- Obtén la IP del dispositivo Android
```
adb shell ip route
```
- Conecta por Wi-Fi
```
adb connect 192.168.1.42:5555
```
- Selecciona el dispositivo normalmente y conectate

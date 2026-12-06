"""Prueba de caja negra para un emulador nuevo de CI."""
import re
import subprocess
import time
import xml.etree.ElementTree as ET

APP = "com.example.train_away"


def adb(*args):
    return subprocess.check_output(["adb", *args], text=True, timeout=30).strip()


def localizar(patron, pulsar=False):
    etiquetas = []
    recuperaciones = 0
    for _ in range(12):
        adb("shell", "uiautomator", "dump", "/sdcard/window.xml")
        raiz = ET.fromstring(adb("exec-out", "cat", "/sdcard/window.xml"))
        if raiz.find(".//node[@text=\"Quickstep isn't responding\"]") is not None:
            cerrar = raiz.find(".//node[@text='Close app']")
            if cerrar is None or recuperaciones >= 2:
                raise AssertionError("El lanzador Quickstep sigue bloqueado")
            pulsar_nodo(cerrar)
            recuperaciones += 1
            abrir()
            continue
        etiquetas = []
        for nodo in raiz.iter("node"):
            valores = [nodo.get("content-desc", ""), nodo.get("text", "")]
            etiquetas.extend(v for v in valores if v)
            if any(re.fullmatch(patron, v, re.S | re.I) for v in valores):
                if pulsar:
                    pulsar_nodo(nodo)
                return
        time.sleep(0.5)
    raise AssertionError(f"No se encontró {patron!r}. Pantalla: {etiquetas!r}")


def pulsar_nodo(nodo):
    x, y, xx, yy = map(int, re.findall(r"\d+", nodo.get("bounds")))
    adb("shell", "input", "tap", str((x+xx)//2), str((y+yy)//2))


def abrir():
    adb("shell", "am", "start", "-W", "-n", APP + "/.MainActivity")


def main():
    adb("install", "build/app/outputs/flutter-apk/app-debug.apk")
    adb("shell", "wm", "size", "1080x2400")
    adb("shell", "wm", "density", "320")
    abrir()
    localizar("Reservar", True)
    localizar(".*, 19 de .*", True)
    localizar("Selecciona una hora", True)
    localizar("13:00", True)
    localizar("Continuar", True)
    localizar("Confirmar", True)
    localizar("Sí", True)
    localizar("Ver mis reservas", True)
    trayecto = ".*Estación Norte de Madrid.*Estación Sur de Barcelona.*"
    localizar(trayecto)
    adb("shell", "am", "force-stop", APP)
    procesos = adb("shell", "ps", "-A").splitlines()
    assert all(fila.split()[-1] != APP for fila in procesos if fila.strip())
    abrir()
    localizar("Mis reservas.*", True)
    localizar(trayecto, True)
    localizar(".*Reserva n.º 1.*")
    localizar(".*13:00.*")
    print("Reserva confirmada, recuperada tras cerrar el proceso y abierta por ID.")


if __name__ == "__main__":
    main()

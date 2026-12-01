# AWDL Manager para macOS

## Vista previa v0.2.0

Detección automática de interfaces, barra de menús nativa, ocho idiomas y compilación PKG universal para macOS 13+. El servicio arranca con el sistema y el menú con la sesión (configurable por separado). Cambiar de modo requiere autorización de administrador. Vista previa sin firma ni notarización; desinstalar primero la versión antigua. `make pkg` genera archivos en `build/dist/`. Consulte [la guía actual](../README.md). Lo siguiente es una referencia de la CLI anterior.

**v0.1.0 — vista previa experimental del código fuente.** Gestiona AWDL según la ruta LAN real para reducir la latencia y la variación del retardo Wi-Fi.

[English](../README.md) · [Seguridad](../SECURITY.md) · [Pruebas](TESTING.md)

## Funciones
auto: suprime AWDL con Wi-Fi, lo permite con interfaces cableadas configuradas y no actúa si la ruta es desconocida. block: desactiva AWDL al detectar su reactivación. allow: permite AWDL. status: muestra el estado. Escucha eventos de rutas y verifica cada cinco segundos como respaldo. No impide que macOS intente reactivar AWDL. AirDrop y otras funciones de Continuity pueden verse afectadas.

## Instalación
Requiere macOS, Xcode Command Line Tools y permisos de administrador. Revisar el código y compilar como usuario normal:
```sh
make test
make
networksetup -listallhardwareports
route -n get 192.168.1.1
```
Ejemplo: sustituir la IPv4 LAN y las interfaces por las reales. Usar - si no hay interfaz cableada.
```sh
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```
No usa SUID, no modifica SIP ni descarga código adicional. No relajar permisos del sistema si falla la comprobación.

## Control y desinstalación
```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
sudo "$CTL" block
sudo "$CTL" allow
sudo "$CTL" auto
sudo /bin/bash uninstall.sh
```
Para actualizar, desinstalar y volver a compilar. Sin interfaz gráfica de barra de menús. Pendientes las pruebas en Mac real, suspensión, consumo y cambio a Ethernet. Una ruta desconocida puede dejar AWDL desactivado; usar allow si hace falta. Licencia MIT.

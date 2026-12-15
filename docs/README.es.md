# AWDL Manager para macOS

**v0.3.3 — vista previa de desarrollo.** Gestiona AWDL según la ruta de red real para reducir las variaciones de latencia Wi-Fi.

[English](../README.md) · [Descarga](https://github.com/yfsfan/AWDL-Manager/releases) · [Seguridad](../SECURITY.md) · [Pruebas](TESTING.md)

<p align="center">
  <img src="awdl-manager-v0.3.2.webp" alt="AWDL Manager v0.3.2 en funcionamiento: Ethernet, AWDL activado, servicio activo" width="320">
</p>

<p align="center"><sub>AWDL Manager v0.3.2 en funcionamiento: Ethernet, AWDL activado, servicio activo</sub></p>

v0.3.2 ha superado una prueba inicial de instalación y ocultación del icono en un Mac Apple Silicon. Consulta el [registro de pruebas](TESTING.md) para las verificaciones pendientes.

## Funciones
- Automatic: inhibe AWDL en Wi-Fi, lo permite en Ethernet e intenta restaurarlo una vez al cambiar; no modifica rutas desconocidas. Block desactiva las reactivaciones; Allow permite sin forzar continuamente.
- Si una VPN controla la ruta predeterminada, comprueba una única puerta de enlace IPv4 física; no hace suposiciones ante varias puertas o rutas desconocidas.
- Icono nativo AW/DL (opaco UP, atenuado DOWN, ? desconocido), modo abreviado opcional y panel de tres columnas: red, AWDL y servicio.
- Demonio C al arrancar, menú Swift/AppKit al iniciar sesión con ajuste independiente. Eventos de rutas, intervalo mínimo de 250 ms y comprobación de respaldo cada 5 s.
- El administrador de la consola activa cambia de modo sin repetir la contraseña. Los procesos del mismo usuario tienen este permiso limitado; la interfaz no se ejecuta como root.
- PKG universal Apple Silicon/Intel y desinstalador separado. Sin dependencias externas de ejecución, telemetría, cambios SUID ni SIP.

**Ocultar icono de la barra de menús** no cambia el servicio, el modo ni el inicio de sesión y no requiere autorización de administrador. Se conserva la preferencia al iniciar sesión y al actualizar; se pausa la actualización visual. Abre AWDL Manager desde Aplicaciones o Spotlight para mostrar el icono de nuevo. Para detener el servicio, sal de AWDL Manager.

**Show Mode in Menu Bar** y **Start Menu at Login** son elementos nativos de menú con marca de verificación. La marca indica activación; seleccionar el elemento cambia el ajuste. El segundo lee y verifica el ajuste de inicio de sesión de launchd del usuario, no el servicio del sistema. Si el estado es desconocido, no se puede operar. Sin consultas periódicas adicionales; se conservan los ajustes. La captura corresponde a v0.3.2; obtener v0.3.3 desde CI antes de publicar.

## Instalación y actualización
Objetivo de compilación macOS 13+, probado inicialmente en un único Mac Apple Silicon. Sin firma Developer ID ni notarización. Revisar el código; no desactivar Gatekeeper ni SIP.

Descargar PKG y SHA256SUMS.txt de [Releases](https://github.com/yfsfan/AWDL-Manager/releases) o [CI](https://github.com/yfsfan/AWDL-Manager/actions). `shasum -a 256 -c SHA256SUMS.txt` comprueba integridad, no identidad. Abrir `AWDL-Manager-0.3.3-preview.pkg` y autenticar. Instalación nueva en Automatic. Las instalaciones PKG v0.2/v0.3 sanas con detección automática permiten actualizar encima: intenta cerrar y reabrir el menú, conservando modo y ajustes de inicio de sesión. Cerrar menús de otros usuarios; instalaciones CLI, personalizadas, incompletas o desactivadas quedan excluidas. Hacer copia previa; abrir la app en Applications si no aparece.

## Uso, compilación y desinstalación
Abre el menú y mantén pulsada la tecla Opción (⌥) para sustituir Open Project por Copy Diagnostics.

Copy Diagnostics copia estados a petición sin registros brutos, nombres de usuario ni IP. Salir de AWDL Manager detiene el demonio e intenta restaurar AWDL.
Con Xcode Command Line Tools ejecutar `make test` y `make pkg` sin privilegios (build/dist/). CLI, rutas personalizadas y recuperación: [guía completa](../README.md).
Cerrar todos los menús y abrir `AWDL-Manager-Uninstall-0.3.3-preview.pkg` (Install ejecuta la desinstalación), o ejecutar `sudo /bin/bash uninstall.sh` desde código revisado. Elimina servicios y archivos conocidos e intenta restaurar AWDL; no garantiza eliminar todas las preferencias personales.


Salir y volver a abrir tras la parada puede requerir autorización de administrador; los cambios normales de modo siguen sin autenticación repetida. Se conservan el modo y los ajustes de inicio. Si falla, el menú permanece disponible; Start Service permite reintentar. Iniciar el servicio antes de actualizar.

## Limitaciones
Puede afectar AirDrop, Sidecar y AirPlay entre pares. No impide todos los intentos de activación ni picos de latencia; una ruta desconocida no restaura AWDL. Actualización normal, reinicio, suspensión con cable, rechazo de un no administrador, desinstalación y reinstalación observados en un Mac. Recuperación ante fallos, otros equipos/OS, múltiples usuarios y consumo a largo plazo pendientes. No es una versión estable ni auditada.

Licencia MIT. No afiliado a Apple.

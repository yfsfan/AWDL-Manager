# AWDL Manager für macOS

## Vorschau v0.2.0

Automatische Schnittstellenerkennung, native Menüleiste, acht Sprachen und universelle PKG-Erstellung für macOS 13+. Der Dienst startet beim Booten, das Menü bei der Anmeldung (separat abschaltbar). Moduswechsel erfordern Administratorfreigabe. Uns signierte/nicht notarisierte Vorschau; alte Version zuerst entfernen. `make pkg` erzeugt Dateien in `build/dist/`. Siehe [aktuelle Anleitung](../README.md). Unten folgt die ältere CLI-Referenz.

**v0.1.0 — experimentelle Quellcode-Vorschau.** Verwaltet AWDL anhand der tatsächlichen LAN-Route und reduziert WLAN-Latenzschwankungen.

[English](../README.md) · [Sicherheit](../SECURITY.md) · [Tests](TESTING.md)

## Funktionen
auto: AWDL bei WLAN unterdrücken, bei ausdrücklich konfigurierten Kabelschnittstellen erlauben; unbekannte Route unverändert lassen. block: AWDL nach erneuter Aktivierung deaktivieren. allow: AWDL erlauben. status: Status anzeigen. Routing-Ereignisse und eine Ersatzprüfung alle fünf Sekunden werden verwendet. Das Programm verhindert nicht den Aktivierungsversuch von macOS selbst. AirDrop und andere Continuity-Funktionen können beeinträchtigt werden.

## Installation
macOS, Xcode Command Line Tools und Administratorrechte erforderlich. Quellcode prüfen und als normaler Benutzer kompilieren:
```sh
make test
make
networksetup -listallhardwareports
route -n get 192.168.1.1
```
Beispiel: LAN-IPv4 und tatsächliche Schnittstellen ersetzen. Ohne Kabelschnittstelle - angeben.
```sh
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```
Kein SUID, keine SIP-Änderung, kein zusätzlicher Code-Download. Bei fehlgeschlagener Berechtigungsprüfung keine Systemberechtigungen lockern.

## Steuerung und Deinstallation
```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
sudo "$CTL" block
sudo "$CTL" allow
sudo "$CTL" auto
sudo /bin/bash uninstall.sh
```
Vor Updates deinstallieren und neu kompilieren. Keine Menüleisten-GUI. Tests auf echter Hardware, Ruhezustand, Energieverbrauch und Kabelwechsel stehen aus. Bei unbekannter Route kann AWDL deaktiviert bleiben; dann allow verwenden. MIT-Lizenz.

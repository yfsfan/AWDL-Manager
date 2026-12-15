# AWDL Manager für macOS

**v0.3.3 – Entwicklungsvorschau.** Verwaltet AWDL anhand der tatsächlichen Netzwerkroute, um WLAN-Latenzschwankungen zu verringern.

[English](../README.md) · [Download](https://github.com/yfsfan/AWDL-Manager/releases) · [Sicherheit](../SECURITY.md) · [Tests](TESTING.md)

<p align="center">
  <img src="awdl-manager-v0.3.2.webp" alt="AWDL Manager v0.3.2 in Betrieb: Ethernet, AWDL aktiv, Dienst läuft" width="320">
</p>

<p align="center"><sub>AWDL Manager v0.3.2 in Betrieb: Ethernet, AWDL aktiv, Dienst läuft</sub></p>

v0.3.2 wurde auf einem Apple Silicon Mac erfolgreich installiert; das Ausblenden des Symbols wurde zunächst erprobt. Weitere Prüfungen siehe [Testprotokoll](TESTING.md).

## Funktionen
- Automatic: AWDL bei WLAN unterdrücken, bei Ethernet erlauben und beim Wechsel einmal wiederherstellen; unbekannte Routen unverändert lassen. Block unterdrückt erneute Aktivierung; Allow erzwingt keine dauerhafte Aktivierung.
- Bei VPN-Standardroute wird ein eindeutiges physisches IPv4-Gateway geprüft; bei mehreren Gateways oder unbekannter Route keine Annahmen.
- Native AW/DL-Anzeige (kräftig UP, blass DOWN, ? unbekannt), optionale Modusanzeige und drei Statusspalten für Netzwerk, AWDL und Dienst.
- C-Daemon beim Systemstart, Swift/AppKit-Menü bei Anmeldung separat konfigurierbar. Routenereignisse, 250 ms Mindestintervall und 5 Sekunden Ersatzprüfung.
- Aktiver Konsolenadministrator wechselt Modi ohne erneute Passworteingabe. Prozesse desselben Benutzers besitzen diese begrenzte Berechtigung; die GUI läuft nicht als root.
- universelles Apple-Silicon/Intel-PKG, separates Deinstallationspaket; keine externen Laufzeitabhängigkeiten, Telemetrie, SUID- oder SIP-Änderungen.

**Menüleistensymbol ausblenden** lässt Dienst, Modus und Anmeldeeinstellung unverändert; keine Administratorautorisierung erforderlich. Die Einstellung bleibt bei Anmeldestart und Upgrade erhalten; die Anzeigeaktualisierung pausiert. Zum Wiederanzeigen AWDL Manager aus Programme oder Spotlight öffnen. Zum Stoppen des Dienstes AWDL Manager beenden.

**Show Mode in Menu Bar** und **Start Menu at Login** sind native Menüeinträge mit Häkchen. Ein Häkchen bedeutet aktiviert; durch Auswahl wird die Einstellung umgeschaltet. Letzterer liest und prüft die launchd-Anmeldeeinstellung des Benutzers, nicht den Systemdienst. Bei unbekanntem Zustand ist er nicht bedienbar. Keine zusätzliche periodische Abfrage; Einstellungen bleiben erhalten. Das Bild zeigt v0.3.2; v0.3.3 bis zur Veröffentlichung aus CI beziehen.

## Installation und Upgrade
Buildziel macOS 13+, bisher nur auf einem Apple-Silicon-Mac praktisch getestet. Keine Developer-ID-Signatur oder Notarisierung. Quellcode prüfen; Gatekeeper und SIP nicht deaktivieren.

PKGs und SHA256SUMS.txt aus [Releases](https://github.com/yfsfan/AWDL-Manager/releases) oder [CI](https://github.com/yfsfan/AWDL-Manager/actions) beziehen. `shasum -a 256 -c SHA256SUMS.txt` prüft Integrität, nicht Identität. `AWDL-Manager-0.3.3-preview.pkg` öffnen und authentifizieren. Neuinstallation startet in Automatic. Intakte v0.2/v0.3-PKG-Installationen mit automatischer Erkennung können überschrieben werden; Menü wird nach Möglichkeit beendet und neu gestartet, Modus und Anmeldeeinstellungen bleiben erhalten. Andere Benutzermenüs vorher beenden. CLI-, angepasste, unvollständige oder deaktivierte Installationen sind ausgeschlossen. Vorher sichern; falls nötig App aus Applications öffnen.

## Bedienung, Build und Deinstallation
Öffnen Sie das Menü und halten Sie die Optionstaste (⌥) gedrückt, um Open Project durch Copy Diagnostics zu ersetzen.

Copy Diagnostics kopiert Statusdaten auf Anfrage ohne Rohlogs, Benutzernamen oder IPs. AWDL Manager beenden stoppt den Daemon und versucht AWDL wiederherzustellen.
Mit Xcode Command Line Tools als normaler Benutzer `make test` und `make pkg` ausführen (build/dist/). CLI, eigene Routen und Wiederherstellung: [ausführliche Anleitung](../README.md).
Alle Menüs beenden und `AWDL-Manager-Uninstall-0.3.3-preview.pkg` öffnen (Install führt die Deinstallation aus) oder `sudo /bin/bash uninstall.sh` aus geprüftem Quellcode ausführen. Entfernt bekannte Dateien und Dienste und versucht AWDL zu aktivieren; persönliche Einstellungen werden nicht vollständig entfernt.


Beenden und erneutes Öffnen nach dem Stopp können Administratorautorisierung erfordern; normale Moduswechsel bleiben ohne erneute Freigabe. Modus und Startoptionen bleiben erhalten. Bei Fehler bleibt das Menü sichtbar; Start Service ermöglicht einen erneuten Versuch. Vor einem Upgrade den Dienst starten.

## Grenzen
AirDrop, Sidecar und Peer-to-Peer-AirPlay können beeinträchtigt sein. Aktivierungsversuche und Latenzspitzen lassen sich nicht vollständig verhindern; unbekannte Routen stellen AWDL nicht automatisch wieder her. Normales Upgrade, Neustart, kabelgebundener Ruhezustand, Ablehnung eines Nichtadministrators, Deinstallation und Neuinstallation wurden auf einem Mac beobachtet. Fehlerwiederherstellung, weitere Geräte/OS, Mehrbenutzertests und Langzeitenergieverbrauch bleiben offen. Kein stabiler oder auditierter Release.

MIT-Lizenz. Nicht mit Apple verbunden.

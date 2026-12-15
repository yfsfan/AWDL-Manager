# AWDL Manager for macOS

**v0.3.3 — development preview; limited real-machine testing, not a stable release.** A lightweight, open-source tool for reducing Wi-Fi latency spikes associated with Apple Wireless Direct Link (AWDL).

[简体中文](docs/README.zh-CN.md) · [繁體中文](docs/README.zh-TW.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md) · [Deutsch](docs/README.de.md) · [Français](docs/README.fr.md) · [Español](docs/README.es.md)

<p align="center">
  <img src="docs/awdl-manager-v0.3.2.webp" alt="AWDL Manager v0.3.2 — native menu, Ethernet, AWDL enabled, service running" width="320">
</p>

<p align="center"><sub>AWDL Manager v0.3.2 — native menu, Ethernet, AWDL enabled, service running</sub></p>

v0.3.2 has passed initial installation and icon-hiding testing on one Apple Silicon Mac. See [test records](docs/TESTING.md) for remaining checks.

## Features

The compact borderless AW/DL monogram is the default. Solid full-opacity letters mean the AWDL interface is up; dim filled letters mean down, and AW above a centered question mark means unknown. All three use the same borderless square footprint. Open the menu or use its tooltip for exact status. Optional expanded display appends only the short mode token (auto, block, allow, or ?); the entire template shares the actual AWDL state opacity, with no redundant text or arrows. A single three-column native status strip displays network, AWDL and service state. Network inspection runs only when opening the menu and uses the same route classifiers; it is a separate live diagnostic, not a daemon acknowledgment. A native app icon is generated offline during package builds.

- Automatic mode: suppress AWDL on a recognized Wi-Fi route, allow it on a recognized wired route, and leave it unchanged if the route is unknown.
- Explicit Block and Allow modes; status in the menu bar.
- Automatic IPv4 gateway and physical interface detection using macOS SystemConfiguration, with an explicit CLI configuration option.
- Native C event-driven daemon with five-second fallback and 250 ms minimum reconciliation interval.
- System LaunchDaemon starts at boot, before login. The optional unprivileged Swift/AppKit menu starts at GUI login; its login setting can be changed independently of the daemon.
- Universal Apple Silicon / Intel package build, installation and uninstallation scripts. No third-party runtime dependencies, SUID or SIP changes.

AWDL is required by some AirDrop, Sidecar, peer-to-peer AirPlay and other Continuity features. Suppression can affect them. This utility reacts **after** macOS activates AWDL; it cannot prevent an activation attempt or guarantee zero latency spikes.

**Hide Menu Bar Icon** hides the icon without stopping AWDL Manager or changing the saved mode or login setting. The per-user preference survives login-agent starts and upgrades; while hidden, the menu's three-second refresh timer is stopped. To show the icon again, open AWDL Manager from Applications (or Spotlight). This does not restart a running daemon or request administrator privileges. Use **Quit AWDL Manager** instead to stop the service.

**Show Mode in Menu Bar** and **Start Menu at Login** are independent native checked menu items. A checkmark means enabled; select the item to toggle it. The latter reads and verifies the user's launchd login override (not whether the system daemon is running). Unknown settings are labeled and temporarily unavailable rather than shown as OFF. No additional polling; existing preferences are preserved. The screenshot is still from v0.3.2; v0.3.3 is available from CI until published.

## Install (preview)

macOS 13 or later is the build target. Actual compatibility across versions and Macs remains to be tested. Preview packages are unsigned and not notarized. Review the source and verify the build before granting administrator access. Do not disable Gatekeeper or SIP.

1. Download the installer, uninstaller and checksums from [GitHub Releases](https://github.com/yfsfan/AWDL-Manager/releases). CI builds are also available from [Actions](https://github.com/yfsfan/AWDL-Manager/actions). Alternatively build from source as an ordinary user (Xcode Command Line Tools required only for building).
2. For a healthy v0.2.0/v0.3.0/v0.3.1/v0.3.2/v0.3.3 PKG installation with automatic discovery, install over the old version. The installer attempts to stop the current console user's installed menu safely and restart it if login startup is not disabled. Sign out other users running the menu before upgrading. The preview preserves the saved mode and leaves per-user login overrides and preferences untouched. Start the service before upgrading if you previously quit it. CLI-only, disabled, custom-configured or partial installs are not supported by in-place upgrade. Back up first; initial real-machine upgrade and menu restoration have been observed on one Apple Silicon Mac, including v0.3.1 after a menu-stop failure and successful manual recovery; interrupted payload and other environments remain unverified.
3. Open the installer on the startup disk, authenticate and follow Installer. If macOS blocks the unsigned package, prefer building from reviewed source rather than weakening system security.
4. A fresh install starts in Automatic mode; an upgrade restores the previous mode. The installer attempts to start the current console user's menu if login startup is not disabled; if launchd cannot start it, open **AWDL Manager** in Applications. Menu login startup is enabled by default unless macOS or a previous per-user setting disables it. Installing v0.3 delegates the three fixed mode changes to the active console administrator; no further password should be needed. Any local process under that user identity can request the same three modes; other users are denied. See SECURITY.md.

Build from the development branch:

```sh
git clone --branch v0.3.3-preview https://github.com/yfsfan/AWDL-Manager.git
cd AWDL-Manager
make test
make pkg
```

Expected outputs in `build/dist/`:

- `AWDL-Manager-0.3.3-preview.pkg`
- `AWDL-Manager-Uninstall-0.3.3-preview.pkg`
- `SHA256SUMS.txt`

Check the downloaded files against the checksums. A matching checksum establishes integrity, not developer identity.

## Interrupted upgrade recovery (preview)

The installer backs up the old files before stopping the service. If postinstall fails, it attempts to restore them. If the payload fails before postinstall or installation is interrupted, automatic recovery cannot be guaranteed. Inspect the root-owned backup and, if complete, run:

```sh
sudo /bin/bash /Library/PrivilegedHelperTools/io.github.awdlmanager.upgrade-backup/recover-upgrade
```

Recovery restores the previous files and daemon, not Installer receipts. The backup is retained after recovery; review it before removing it or retrying. An unsafe/foreign app path or incomplete backup causes recovery to refuse. Only the supported, healthy PKG upgrade path is in scope.

## How automatic mode works

The daemon discovers the primary IPv4 service's router using SystemConfiguration and checks the actual route to that numeric address. It classifies recognized physical `enN` interfaces by their macOS interface type, not localized hardware labels or assumed interface numbers. If the global probe is not a recognized active physical interface (for example, a VPN owns the default route), the daemon inspects active IPv4 service state. When all eligible physical services share one numeric router, it checks the actual unscoped route to that router and accepts it only if it resolves to an eligible active physical service. Different physical gateways, missing data, tunnels, bridges or rejected routes remain unknown. No VPN-specific rules or hardcoded addresses are used. This is a route probe, not a reachability test; it sends no application-level request. IPv6-only and unusual Thunderbolt bridges may need manual control. The GUI shows the AWDL flag, saved policy and service status; it does not claim that AWDL traffic is active merely because the flag is up.

CLI-only installation, without menu or package:

```sh
make test
make
sudo /bin/bash install.sh
```

To override discovery, first inspect both wired and wireless routes. Then uninstall the prior version and use an explicit local IPv4 target and actual interface names (example only):

```sh
networksetup -listallhardwareports
route -n get 192.168.1.1
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```

Use `-` for no wired interfaces. An unknown route does not automatically restore AWDL that was previously suppressed; choose Allow when needed.

## Diagnostics

Open the menu, hold **Option (⌥)** to replace **Open Project** with **Copy Diagnostics**, then select it to copy a small, on-demand status report (version, macOS, process architecture, network interface, mode, AWDL state, service state and menu login override). No raw logs, usernames, IP addresses, telemetry, or historical counters are collected. Review the report before sharing. The existing macOS unified log remains available for deeper troubleshooting.

## Control and uninstall

```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
"$CTL" auto
"$CTL" block
"$CTL" allow
```

Allow restores AWDL once on entering that policy, rather than forcing it up repeatedly. Existing direct ifconfig aliases do not change the saved mode. The menu app uses a narrow local socket via an unprivileged client and never runs as root. The sudo CLI remains available. Quit AWDL Manager requests macOS administrator authorization, unloads the system job (preventing KeepAlive restart), verifies the daemon is gone, restores AWDL UP and then closes the menu. Reopening the app after a full quit requests authorization to bootstrap the service; Start Service appears when it is unavailable. A failed or cancelled operation leaves the menu visible. The saved mode and startup settings are unchanged; the system daemon starts again at the next boot if enabled. Normal mode changes still use the existing limited IPC without repeated elevation. Root CLI alternatives: `sudo "$CTL" stop` and `sudo "$CTL" start`. The v0.3.1 overlay upgrade and the new menu were observed on one Apple Silicon Mac; full quit, reopening and authorization cancellation are still unverified.

Quit any manually opened menu instances, sign out other GUI users, then open the uninstall package (macOS Installer uses the button **Install**, but this package executes the removal script) or run from reviewed source:

```sh
sudo /bin/bash uninstall.sh
```

The uninstaller stops the daemon, removes its known files and menu application, and requests AWDL restoration. User preferences and caches are not exhaustively removed or verified.

## Validation

See [testing](docs/TESTING.md), [security](SECURITY.md) and [changelog](CHANGELOG.md). v0.1's manually configured wired/Wi-Fi policy and repeated AWDL suppression were observed working on an Apple Silicon Mac. Initial v0.3 Apple Silicon tests also cover VPN route fallback, password-free administrator changes, package upgrade, menu restoration, diagnostics, initial unauthorized caller rejection, reboot, wired sleep/wake, uninstall and reinstall. Broader authorization, sleep/wake, failure recovery and compatibility remain to be validated. Do not treat this preview as a stable, audited or notarized release.

MIT License. Not affiliated with Apple.

# AWDL Manager for macOS

**Experimental v0.1.0 — source preview.** Automatically manage Apple Wireless Direct Link (AWDL) based on the route your Mac actually uses. Intended for low-jitter Wi-Fi remote desktops, streaming and LAN services while retaining Apple Continuity when wired.

[简体中文](docs/README.zh-CN.md) · [繁體中文](docs/README.zh-TW.md) · [日本語](docs/README.ja.md) · [한국어](docs/README.ko.md) · [Deutsch](docs/README.de.md) · [Français](docs/README.fr.md) · [Español](docs/README.es.md)

## What it does

| Mode | Behavior |
| --- | --- |
| `auto` | Route to a configured IPv4 destination via Wi-Fi: suppress AWDL. Via an explicitly listed wired interface: allow AWDL and restore it once on transition. Unknown route: do not change AWDL. |
| `block` | Detect AWDL coming up and bring it down again, regardless of route. |
| `allow` | Restore AWDL once when entering this mode; stop suppressing it. |
| `status` | Show saved mode, service registration and interface flags. |

macOS may re-enable AWDL during normal use or after sleep. This utility **reacts after activation**; it cannot stop macOS from attempting to enable AWDL or guarantee zero latency spikes. AirDrop, peer-to-peer AirPlay, Sidecar and other Continuity features may be impaired while blocked.

The daemon listens to BSD routing/interface events, debounces checks (250 ms minimum between reconciliations), ignores route-query replies, and uses a 5-second fallback. It checks actual routes to a numeric destination, not just the default route, which may be a VPN tunnel. It does not infer that an unknown `utun` or virtual interface is Ethernet. Only specified interfaces count as wired. The route probe does not send an application-level network request. It does not prove the destination is reachable.

## Requirements and installation

Target: modern macOS (Apple Silicon or Intel), Xcode Command Line Tools (`xcode-select --install` if absent), administrator access. Actual macOS version compatibility and power consumption are not yet verified. No external runtime dependencies, no SUID helper, no SIP changes. Review the source before running any command as root. Build as a normal user:

```sh
make test
make
networksetup -listallhardwareports
route -n get 192.168.1.1
```

Select a stable **numeric IPv4 LAN target** (for example your own gateway or a remote desktop host; not your own IP), your actual Wi-Fi interface and the actual wired interface(s). The following is an example, not universal:

```sh
sudo /bin/bash install.sh 192.168.1.1 en0 en5,en6
```

Use `-` instead of a wired list if there is no wired interface. For Thunderbolt Ethernet, USB Ethernet or a Thunderbolt Bridge, include the interface name reported by `route -n get TARGET` when wired. Confirm route output both with and without a cable. If VPN routing changes the target route to an unlisted interface, auto leaves AWDL unchanged. A route may follow a default gateway away from home; choose a target appropriate to the intended use. In uncertain environments use manual modes.

The installer refuses an existing installation, requires root-owned non-group/world-writable privileged directories, installs a root-owned daemon and mode control, and registers a system LaunchDaemon. No network download or dependency installation is performed by the installer. It starts in `auto`. If the install fails, inspect the output; do not relax system directory permissions to make it succeed.

## Control

```sh
CTL=/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl
"$CTL" status
sudo "$CTL" block
sudo "$CTL" allow
sudo "$CTL" auto
```

Optional shell convenience: `alias awdlctl='/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl'` (use the full path with `sudo`). Existing manual `ifconfig` aliases do not change the daemon mode. While in `block`, manually enabling AWDL will be undone. Use `allow` first. A new mode is saved atomically and signaled to launchd; fallback reconciliation covers missed signals. The service restores AWDL only on entering an allow policy, not continuously. If it remains down, use `sudo /sbin/ifconfig awdl0 up` after choosing `allow`.

Logs and diagnosis:

```sh
sudo launchctl print system/io.github.awdlmanager
log show --last 15m --predicate 'process == "awdl-manager"'
/sbin/ifconfig awdl0 | head -n 1
```

## Uninstall / update

From the reviewed source directory:

```sh
sudo /bin/bash uninstall.sh
```

This stops the service, removes only its named installed files, and requests AWDL restoration. It does not delete arbitrary files. For an update, uninstall then rebuild and reinstall with your chosen interfaces. Do not use `curl | bash` or install unreviewed builds.

## Testing and limitations

See [TESTING.md](docs/TESTING.md) and [SECURITY.md](SECURITY.md). Policy and route-parser tests are portable; a macOS build workflow is included but its result has not been observed. The daemon, sleep/wake, real interface changes, root installation and battery usage require testing on a physical Mac before a stable release. This is a command-line preview, not a signed/notarized GUI app. No menu-bar UI yet. No guarantee against transient jitter, missed events, or OS changes.

Licensed under the MIT License. No affiliation with Apple.

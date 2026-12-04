# AWDL Manager v0.3.0 — Public Preview

A lightweight native macOS utility to manage Apple Wireless Direct Link (AWDL) based on the actual network route.

## Highlights
- Automatic, Block and Allow modes; conservative VPN physical-gateway fallback.
- Native AW/DL menu icon with optional short mode text and three-column status panel.
- Active console administrator can change the three fixed modes without repeated elevation. The capability belongs to the user identity, not the app alone.
- Healthy v0.2/v0.3 PKG installations can upgrade in place with saved mode and login preference preservation, automatic menu stop/restart, and best-effort recovery.
- Separate system daemon and menu login lifecycle, on-demand diagnostics, eight menu languages.
- Universal Apple Silicon/Intel build targeting macOS 13+, standalone uninstall PKG, no third-party runtime dependencies or telemetry.

## Downloads
- AWDL-Manager-0.3.0-preview.pkg
- AWDL-Manager-Uninstall-0.3.0-preview.pkg
- SHA256SUMS.txt

Run `shasum -a 256 -c SHA256SUMS.txt` in the download directory. Checksums verify integrity, not publisher identity. Packages are not Developer ID signed or notarized. Review the source before granting administrator privileges; do not disable Gatekeeper or SIP. The uninstaller uses the standard Installer "Install" button to execute removal.

## Validation and limitations
Normal install, upgrade, menu restoration, mode persistence, wired/Wi-Fi and VPN switching, inactive non-admin and invalid-mode rejection, reboot, wired sleep/wake, uninstall and reinstall were observed on one Apple Silicon Mac. CI builds both architectures; Intel and broad macOS runtime coverage are not established. One initial login registration discrepancy did not recur on the next reboot. Active standard-user/inactive administrator tests, broader sleep/wake, long-term energy measurements and interrupted-install recovery remain outstanding. This is a public pre-release, not a security-audited or stable build.

AWDL suppression can affect AirDrop, Sidecar and peer-to-peer AirPlay. It cannot prevent macOS activation attempts or guarantee zero latency spikes. Unknown routes leave the interface unchanged; manually choose Allow if needed.

See the README, SECURITY.md and docs/TESTING.md for details. MIT license; not affiliated with Apple.

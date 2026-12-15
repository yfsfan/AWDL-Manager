# AWDL Manager v0.3.3 — Public Preview

## What's new
- Merge the two login startup commands into one native checked **Start Menu at Login** item. Read the current user's launchd setting and verify changes before showing the new state.
- Retain **Show Mode in Menu Bar** as a native checked item, with existing preferences preserved.
- Keep **Open Project** visible by default. Hold **Option (⌥)** in the menu to reveal **Copy Diagnostics** in its place.
- Remove the experimental switch views and direct window callback invocation. No new persistent process, timer, keyboard listener or third-party runtime dependency. The root daemon and AWDL policy are unchanged.

## Downloads
- AWDL-Manager-0.3.3-preview.pkg
- AWDL-Manager-Uninstall-0.3.3-preview.pkg
- SHA256SUMS.txt

In the download directory, run `shasum -a 256 -c SHA256SUMS.txt` to verify file integrity, not publisher identity. A healthy supported PKG installation can upgrade in place. Start the service before upgrading if previously quit. The packages are not Developer ID signed or notarized; do not disable Gatekeeper or SIP.

## Validation and limitations
Universal Apple Silicon / Intel build targeting macOS 13+. The accepted CI run [49518837198](https://github.com/yfsfan/AWDL-Manager/actions/runs/49518837198) passed the build, parser tests, packaging and checksum checks. Initial real-machine installation and final menu acceptance were reported on one Apple Silicon Mac. Individual login toggle read-back, actual next-login execution and Option alternate interaction are not separately documented. Wider runtime compatibility, authorization and failure recovery remain limited as described in the test records. This is a public preview, not a stable or security-audited release.

AWDL suppression may affect AirDrop, Sidecar and peer-to-peer AirPlay. See README, SECURITY.md and docs/TESTING.md. MIT license; not affiliated with Apple.

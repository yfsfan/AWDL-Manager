# AWDL Manager v0.3.2 — Public Preview

## What's new
- **Hide Menu Bar Icon** hides the icon without stopping the system service or changing the saved AWDL mode.
- Open AWDL Manager from Applications or Spotlight to reveal the icon again.
- The visibility preference is saved per user; login-agent starts and upgrades are designed to preserve it.
- The menu's existing three-second refresh timer pauses while the icon is hidden and resumes when it is shown.
- Hide remains separate from Quit AWDL Manager. No new resident process, privileged command, or AWDL policy change.

## Downloads
- AWDL-Manager-0.3.2-preview.pkg
- AWDL-Manager-Uninstall-0.3.2-preview.pkg
- SHA256SUMS.txt

In the download directory, run `shasum -a 256 -c SHA256SUMS.txt` to verify integrity, not publisher identity. Start the service before upgrading if previously quit. Packages are not Developer ID signed or notarized; do not disable Gatekeeper or SIP.

## Validation and limitations
Universal Apple Silicon / Intel build targeting macOS 13+. Initial installation and icon hiding were observed on one Apple Silicon Mac. Activity Monitor showed 25.8 MB for the menu app and 3.1 MB for the daemon (28.9 MB combined displayed values, not a measured total physical footprint or energy usage). Individual reopen, reboot persistence, hidden-state network switching and full quit/restart checks remain outstanding. Wider hardware compatibility, authorization and failure recovery limitations remain as documented. This is a public preview, not a stable or security-audited release.

AWDL suppression may affect AirDrop, Sidecar and peer-to-peer AirPlay. See README, SECURITY.md and docs/TESTING.md. MIT license; not affiliated with Apple.

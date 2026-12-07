# AWDL Manager v0.3.1 — Public Preview

## Changes
- Replace Quit Menu (Keep Service) with Quit AWDL Manager. The explicit quit action requests administrator authorization, stops the system service, attempts to restore AWDL UP and closes the menu on success.
- Reopen the app to authorize service startup and resume the saved mode. Startup preferences remain unchanged; Auto/Block/Allow retain their existing limited IPC authorization. No new persistent process.
- Improve guarded upgrade handling: verify actual launchd unload state, add diagnostics, and attempt to resume unchanged services on pre-payload failure.
- Update CI Actions runtimes and simplify documentation.

## Downloads
- AWDL-Manager-0.3.1-preview.pkg
- AWDL-Manager-Uninstall-0.3.1-preview.pkg
- SHA256SUMS.txt

Run `shasum -a 256 -c SHA256SUMS.txt` in the download directory. Checksums verify integrity, not publisher identity. Start the service before upgrading if previously quit. Packages are not Developer ID signed or notarized. Do not disable Gatekeeper or SIP.

## Validation and limitations
Build target macOS 13+, Universal Apple Silicon / Intel. The v0.3.0 real-machine tests are documented in TESTING.md. On one Apple Silicon Mac, a failed v0.3.1 preinstall was manually recovered to v0.3.0, and the corrected package subsequently upgraded successfully with the menu and service running. Full quit/reopen, authorization cancellation, automatic failure recovery, interrupted payload recovery and wider runtime compatibility remain unverified. This remains a public preview, not a stable or security-audited build. AWDL suppression may affect AirDrop, Sidecar and peer-to-peer AirPlay. See README, SECURITY.md and docs/TESTING.md for details.

Previous v0.3.0 remains available for reference; downgrading in place is not established.

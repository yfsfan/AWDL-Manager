# Changelog

## 0.3.3 — public preview
- Combine the two login startup commands into one native checked Start Menu at Login item; retain the existing checked Show Mode in Menu Bar item.
- Read the actual user launchd override at visible startup and menu opening; verify changes before displaying the new state. Unknown or unrecognized states cannot be toggled.
- Retain the standard NSMenu interaction and macOS 13+ target. Remove the experimental switch views and direct window callback invocation; no custom controls, focus workaround, added polling timer or resident process.
- Keep Open Project visible by default; hold Option (⌥) in the open menu to reveal Copy Diagnostics as a native alternate item. Diagnostic content and on-demand collection are unchanged.
- Add login override parser tests and package checksum verification to CI. Initial real-machine installation and menu acceptance reported; individual login override toggling, next-login behavior and Option diagnostic interaction are not separately documented.

## 0.3.2 — public preview
- Add Hide Menu Bar Icon: keep the existing daemon and saved mode running without a menu bar icon. Open AWDL Manager from Applications or Spotlight to reveal it again.
- Persist the per-user visibility preference for login-agent starts and upgrades; stop the existing menu refresh timer while hidden and resume it on reveal.
- Preserve the full Quit action and existing authorization boundaries. No changes to the daemon or network policy. Initial installation and icon hiding observed on one Apple Silicon Mac; individual reopen, reboot persistence and hidden-state network switching checks remain outstanding.

## 0.3.1 — public preview
- Replace Quit Menu (Keep Service) with Quit AWDL Manager: explicit administrator-authorized daemon unload, AWDL restoration, then menu exit. Reopening can restore the saved mode through a fixed service start command.
- Preserve startup settings and existing password-free mode changes; no new resident process.
- Update CI Actions to Node.js 24 runtimes.
- Verify actual launchd unload state and resume unchanged services on pre-payload failure; manual recovery and subsequent overlay upgrade observed on one Apple Silicon Mac. Full quit/reopen acceptance is pending.

## 0.3.0 — public preview candidate
- Borderless 2×2 AW/DL status monogram (solid up, dim down, AW / ? for unknown), with optional short mode token, shared icon/text opacity, and accessible exact status.
- Native app icon generated during build; on-demand, read-only interface inspection in menu in a three-column, read-only status strip with native icons and semantic label colors.
- Conservative physical IPv4 gateway fallback for VPN-owned global routes; ambiguous multiple gateways remain unknown.
- On-demand Copy Diagnostics; existing unified logs retained, no history or suppression counters.
- Narrow local mode-control IPC for the active console administrator; removes repeated AppleScript elevation. Active administrator password-free changes observed on one Mac; inactive non-admin and invalid-mode rejection observed; broader authorization tests pending.
- Existing AWDL decision rules retained; network discovery extended with the conservative fallback above. Adds a guarded PKG-to-PKG upgrade path with saved mode preservation, pre-upgrade backup and best-effort file/service recovery. Initial live upgrade and later automatic menu stop/restart observed on one Mac; reboot, wired sleep/wake, uninstall and reinstall observed; interrupted payload recovery still requires disposable-machine testing.

## 0.2.0 preview (historical)
- Automatic IPv4 gateway and physical interface discovery.
- Native localized menu with separate login startup control; system daemon retains boot startup.
- Universal macOS 13+ installer and uninstall package build, with checksum output and CI artifact workflow.
- Explicit CLI installation remains supported. Existing installs must be removed first.
- macOS build and initial Apple Silicon runtime validation completed; not signed/notarized.

## 0.1.0 preview
- Initial event-driven C daemon, explicit interface and target configuration, CLI controls and launchd service.
- Core build/tests passed; wired/Wi-Fi switching and repeated suppression observed on one Apple Silicon Mac.

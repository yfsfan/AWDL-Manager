# Changelog

## 0.3.0 preview (development)
- Borderless 2×2 AW/DL status monogram (solid up, dim down, AW / ? for unknown), with optional short mode token, shared icon/text opacity, and accessible exact status.
- Native app icon generated during build; on-demand, read-only interface inspection in menu in a three-column, read-only status strip with native icons and semantic label colors.
- Conservative physical IPv4 gateway fallback for VPN-owned global routes; ambiguous multiple gateways remain unknown.
- On-demand Copy Diagnostics; existing unified logs retained, no history or suppression counters.
- Narrow local mode-control IPC for the active console administrator; removes repeated AppleScript elevation. Real-machine authorization tests pending.
- Existing AWDL decision rules and discovery algorithms unchanged. Adds a guarded PKG-to-PKG upgrade path with saved mode preservation, pre-upgrade backup and best-effort file/service recovery. Initial live upgrade observed with manual menu exit; automatic menu stop/restart and interrupted payload recovery still require real-machine testing.

## 0.2.0 preview (development)
- Automatic IPv4 gateway and physical interface discovery.
- Native localized menu with separate login startup control; system daemon retains boot startup.
- Universal macOS 13+ installer and uninstall package build, with checksum output and CI artifact workflow.
- Explicit CLI installation remains supported. Existing installs must be removed first.
- Pending macOS build and real-machine validation; not signed/notarized.

## 0.1.0 preview
- Initial event-driven C daemon, explicit interface and target configuration, CLI controls and launchd service.
- Core build/tests passed; wired/Wi-Fi switching and repeated suppression observed on one Apple Silicon Mac.

# AWDL Manager v0.3.1 — public preview candidate

Full quit and restart lifecycle: stop the system service, restore AWDL UP, and close the menu after successful macOS administrator authorization. Reopen the app to authorize service startup and resume the saved mode. Startup preferences remain unchanged; Auto/Block/Allow retain their existing limited IPC authorization. No new persistent process.

The v0.3.0 real-machine tests are documented in TESTING.md. This changed lifecycle still requires Mac acceptance before public release. Packages are not Developer ID signed or notarized; build target macOS 13+, Universal Apple Silicon / Intel. AWDL suppression may affect AirDrop, Sidecar and peer-to-peer AirPlay. See README, SECURITY.md and TESTING.md for limitations.

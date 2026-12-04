# Security model

This is an experimental privileged networking tool, not a security boundary or audited product. Install only source you reviewed and built yourself; root installation inherently trusts the local source tree and compiler. Never execute an unpinned remote install script. The installer copies a locally built executable, does not fetch external code, and fails rather than silently overwriting an existing installation.

- The system LaunchDaemon runs as root because interface changes require privilege. No SUID binaries, custom kernel extensions, SIP modifications, or general-purpose privileged command API.
- The privileged program, control script, and mode file live under `/Library/PrivilegedHelperTools/io.github.awdlmanager`, root-owned and not group/world-writable. The installer checks the relevant directory POSIX permissions. macOS ACLs, local admin access and filesystem compromise are outside this simple check; review ACLs if the machine has unusual permissions.
- The mode file must be a regular root-owned non-writable-by-others file, opened without following symlinks. In v0.2 changing mode requires sudo; v0.3 additionally delegates narrow mode control as described below. Writes are atomic. The daemon does not read user-writable configuration or execute arbitrary commands.
- Only numeric IPv4 targets and validated interface tokens are accepted. Fixed absolute executables `/sbin/route` and `/sbin/ifconfig` are spawned without a shell with a minimal environment; `ifconfig` only receives `awdl0 up/down`. The route query has a bounded output and a one-second read timeout. No network upload, telemetry, update service or remote control API.
- Unknown route/config/interface states cause no AWDL mutation in auto mode. An unknown route does not necessarily restore a previously disabled interface: use allow manually when needed.
- Event handling is bounded and debounced; fallback checks may spawn a route query about every five seconds even while idle. Power usage is not measured. Logs record mode and interface control events, not payloads or browsing data.
- Root persistence remains a meaningful risk. No claim of exhaustive vulnerability review or compatibility. If a privileged file is suspected compromised, stop using the program and investigate before running its uninstall script.

Report reproducible security issues privately to the repository owner; omit private IPs, device addresses and secrets from public issues. The project does not yet have a dedicated security contact or audited releases.

## v0.2 package and menu preview

The menu runs as the logged-in user and invokes only fixed mode-change commands through macOS administrator authentication. The system daemon and GUI LaunchAgent have separate startup lifecycles. The package installs only to the running startup volume and refuses existing files/services; uninstall first. Package build output is not Developer ID signed or notarized; ad-hoc binary signatures are not a trust credential. The automatic router/interface probe uses public SystemConfiguration APIs and treats unknown routes conservatively. Test package install, permissions, login and uninstall on a real Mac before distribution. No unsigned package should be treated as a trusted update solely because it appears in CI.

## v0.3 local mode control preview

The launchd Unix stream socket is local-only and located in the root-owned helper directory. The daemon checks kernel peer credentials and permits only root or the active console administrator (OS group membership). This delegates a narrow capability to **any process running under that user identity**, not just the GUI. No app code-signing identity is asserted. Other local users are rejected, including standard users and inactive administrator sessions. The fixed one-byte request selects only auto, block or allow; no paths, shell commands, arbitrary arguments, or network requests are accepted. The root daemon atomically writes the fixed mode file. The client verifies a root peer. The request handler rate-limits accepts and bounds client-read time; directory-service lookup and filesystem writes may take longer, and local denial of service is not fully excluded. Root CLI remains available if IPC fails. No SUID, sudoers changes, or additional persistent process. Test these authorization boundaries on an actual Mac before release.

## v0.3 upgrade preview

Only a complete, registered v0.2/v0.3 auto-discovery PKG installation is eligible for in-place upgrade. The root-owned backup directory is created before stopping services and contains fixed old paths and mode, not user data. Existing backup or unsafe paths cause refusal. Postinstall attempts recovery on failure; package payload interruption may bypass postinstall, requiring the explicit recovery command. No claim of transactional package receipt rollback, arbitrary manual configuration migration or recovery from all failure types. macOS ACLs and concurrent changes by local administrators are not fully covered by POSIX checks. Real-machine validation and failure injection remain required.

The Copy Diagnostics menu action collects only selected status fields on demand into the local clipboard. No report is sent automatically; review before sharing. Existing unified logs remain unchanged.

The upgrade stops only the fixed installed menu executable in the current console session, checks UID/path again before signaling it under that user's privileges, and refuses running copies in other sessions. It never uses broad process-name killing. Postinstall attempts to bootstrap or kickstart the existing menu agent without changing disabled overrides; failure to show the icon does not prove the daemon failed. Test live upgrade, disabled login and multi-user behavior on macOS.

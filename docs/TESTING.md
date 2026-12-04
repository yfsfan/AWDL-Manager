# Test plan and preview status

## Automated checks

`make test` checks policy modes, explicit interface matching (including VPN/unknown), and BSD route-output parsing. `make` builds the daemon on macOS. CI configuration compiles on `macos-latest`, checks scripts and validates example arguments. It does not install a root daemon or alter networking.

## Physical Mac acceptance tests (pending)

Use a local terminal, not a sole remote-access path. Keep original network settings and a recovery terminal available. Record OS version, route interface, AWDL mode/flags, and timestamps. Do not expose private addresses or MAC addresses in public logs.

1. Baseline: route to gateway and remote host; ping each for 5–10 min with AWDL enabled. Repeat manually disabled.
2. Install reviewed build. Verify root ownership and permissions, launchd registration, and `status`.
3. In auto on Wi-Fi, manually raise AWDL; verify it returns down and compare ping statistics. Repeat over several natural reactivation cycles (one observed cycle on the motivating Mac was roughly three minutes, not a universal interval).
4. Attach Ethernet or Thunderbolt networking: confirm the route interface changes to a configured wired interface and AWDL is allowed. Unplug: confirm automatic suppression on Wi-Fi. Repeat with VPN connected. Test unknown interface and unavailable destination; verify no unsafe assumptions.
5. Sleep/wake on battery and AC; verify reconciliation, process survival, and AWDL state within a reasonable interval. Measure CPU, energy impact and memory under idle and frequent network events.
6. Test manual block/allow/auto; test AirDrop when allowed, Screen Sharing when blocked. Verify switching modes never changes unrelated network interfaces.
7. Test uninstall, check absence of service/files, confirm AWDL up. Test failed install rollback on a disposable test machine.

## Known gaps

No real macOS daemon runtime, wake, Ethernet/Thunderbolt/VPN integration, root installation or energy measurements have been completed in the initial development environment. CI is provided but not yet run. Do not label this stable until those checks pass.

## v0.2 acceptance checklist

- Build both architectures, validate all plists and localization files, expand both packages in CI.
- Fresh install on startup volume, check ownership, boot daemon before login, check menu at login, quit menu and confirm daemon is still running, toggle menu startup and re-login.
- Test physical Wi-Fi and wired routes with automatic discovery, including adapter hotplug and VPN; no mutation for unknown routes. Test missing IPv4 and unusual bridges. Record actual route and policy logs; measure CPU, RSS and child process count.
- Test all mode changes via administrator authorization, cancellation, user without admin privileges, multiple user sessions and duplicate app launches.
- Confirm menu localization, no unrelated traffic or file modifications. Test existing-install refusal, uninstall package and reinstall; verify launchd jobs and AWDL restoration.
- Test sleep/wake, restart, login/logout, and latency over at least 30 minutes of normal operation. Compare with v0.1; a single CPU snapshot is not an energy measurement.

v0.1 real-Mac evidence: wired/Wi-Fi switching and repeated AWDL suppression observed, daemon running without exit, one RSS snapshot ~1.33 MiB and CPU 0.0%. No v0.2 runtime or package install evidence yet.

## v0.3 real-machine authorization acceptance (not yet run)

Use a disposable test Mac or a backed-up test machine. Do not run these steps on an unrelated production installation. After installing a reviewed preview, use the active console administrator to switch Auto, Block and Allow through the menu and confirm that no elevation UI appears, the root-owned mode file contains the selected value, and the AWDL policy applies. Confirm a standard account cannot change mode, an inactive administrator via an independent login cannot change mode, malformed requests fail, and a stalled client does not stop the daemon from reconciling. Use the root CLI as fallback. Repeat TBT unplug/replug in Auto, and verify no persistent process was added. Record resource and startup checks before/after. CI validates build, parser and packaging only; it does not install the root service or establish this boundary.

## On-demand diagnostics

Use Copy Diagnostics in the menu. Compare reported interface and AWDL flag with `awdlctl status` and `route -n get` for the local gateway; confirm no raw log, usernames, IP addresses or hardware identifiers appear. Check with wired and Wi-Fi connections and with the service stopped. No extra recurring collection should occur.

# Test plan and preview status

## Automated checks

`make test` checks policy modes, explicit interface matching (including VPN/unknown), and BSD route-output parsing. `make` builds the daemon on macOS. CI configuration compiles on `macos-latest`, checks scripts and validates example arguments. It does not install a root daemon or alter networking.

## Physical Mac acceptance test procedure

Use a local terminal, not a sole remote-access path. Keep original network settings and a recovery terminal available. Record OS version, route interface, AWDL mode/flags, and timestamps. Do not expose private addresses or MAC addresses in public logs.

1. Baseline: route to gateway and remote host; ping each for 5–10 min with AWDL enabled. Repeat manually disabled.
2. Install reviewed build. Verify root ownership and permissions, launchd registration, and `status`.
3. In auto on Wi-Fi, manually raise AWDL; verify it returns down and compare ping statistics. Repeat over several natural reactivation cycles (one observed cycle on the motivating Mac was roughly three minutes, not a universal interval).
4. Attach Ethernet or Thunderbolt networking: confirm the route interface changes to a configured wired interface and AWDL is allowed. Unplug: confirm automatic suppression on Wi-Fi. Repeat with VPN connected. Test unknown interface and unavailable destination; verify no unsafe assumptions.
5. Sleep/wake on battery and AC; verify reconciliation, process survival, and AWDL state within a reasonable interval. Measure CPU, energy impact and memory under idle and frequent network events.
6. Test manual block/allow/auto; test AirDrop when allowed, Screen Sharing when blocked. Verify switching modes never changes unrelated network interfaces.
7. Test uninstall, check absence of service/files, confirm AWDL up. Test failed install rollback on a disposable test machine.

## Known gaps

The CI and single-Mac observations below do not establish broad hardware or OS compatibility, security audit, sustained energy impact, complete failure recovery or sleep/wake reliability. Published builds remain public previews regardless of GitHub's release label.

## v0.2 acceptance checklist

- Build both architectures, validate all plists and localization files, expand both packages in CI.
- Fresh install on startup volume, check ownership, boot daemon before login, check menu at login, quit menu and confirm daemon is still running, toggle menu startup and re-login.
- Test physical Wi-Fi and wired routes with automatic discovery, including adapter hotplug and VPN; no mutation for unknown routes. Test missing IPv4 and unusual bridges. Record actual route and policy logs; measure CPU, RSS and child process count.
- Test all mode changes via administrator authorization, cancellation, user without admin privileges, multiple user sessions and duplicate app launches.
- Confirm menu localization, no unrelated traffic or file modifications. Test existing-install refusal, uninstall package and reinstall; verify launchd jobs and AWDL restoration.
- Test sleep/wake, restart, login/logout, and latency over at least 30 minutes of normal operation. Compare with v0.1; a single CPU snapshot is not an energy measurement.

v0.1 real-Mac evidence: wired/Wi-Fi switching and repeated AWDL suppression observed, daemon running without exit, one RSS snapshot ~1.33 MiB and CPU 0.0%. v0.2 PKG installation, manual modes and wired/Wi-Fi switching were subsequently observed on one Apple Silicon Mac.

## v0.3 real-machine authorization acceptance

Use a disposable test Mac or a backed-up test machine. Do not run these steps on an unrelated production installation. After installing a reviewed preview, use the active console administrator to switch Auto, Block and Allow through the menu and confirm that no elevation UI appears, the root-owned mode file contains the selected value, and the AWDL policy applies. Confirm a standard account cannot change mode, an inactive administrator via an independent login cannot change mode, malformed requests fail, and a stalled client does not stop the daemon from reconciling. Use the root CLI as fallback. Repeat TBT unplug/replug in Auto, and verify no persistent process was added. Record resource and startup checks before/after. CI validates build, parser and packaging only; it does not install the root service or establish this boundary.

## v0.3 observed acceptance — December 4, 2026

Single Apple Silicon Mac, macOS 27.2.1, tester-reported observations; no claim of Intel runtime coverage.

- CI run [47281983602](https://github.com/yfsfan/AWDL-Manager/actions/runs/47281983602), build `22e9118`: success.
- Initial v0.2 to v0.3 PKG upgrade succeeded after quitting the old menu; later v0.3 preview upgrade succeeded with the old menu running, and the new menu automatically appeared.
- Saved Automatic mode observed after upgrade; active administrator reported successful password-free manual mode changes. An inactive non-admin account (nobody) requesting auto returned 1; an invalid mode returned 2. Mode remained auto and the service remained registered. Active standard-user and inactive administrator tests remain outstanding.
- VPN physical gateway fallback: tester reported correct wired/Wi-Fi identification on cable insertion and removal; no broad VPN compatibility claim.
- Compact monogram, short mode labels and three-column native panel observed in use.
- Copy Diagnostics returned version, OS, architecture, Ethernet interface, automatic mode, UP flag, running service and login override without raw logs or personal identifiers.
- v0.3.0 Activity Monitor snapshot: menu 25.4 MB, daemon 3.1 MB, combined displayed values 28.5 MB. This is a point-in-time memory reading, not a long-term energy test or a like-for-like physical footprint comparison.

- Reboot preserved Block mode; the daemon started and kept AWDL down. Two AC-powered sleep/wake cycles were observed with both process IDs unchanged. Automatic mode sleep/wake across network changes is not established.
- One login initially showed an application task but no named LaunchAgent; manual bootstrap succeeded. A subsequent reboot with application restoration disabled showed the named LaunchAgent running, one daemon and one menu process, auto mode, wired route and AWDL UP. The initial registration discrepancy is not explained.
- Uninstall from Block mode removed both processes, launchd jobs, installed app, helper directory, plists and observed receipts; no upgrade backup was present, and AWDL returned UP. User preferences and caches were not exhaustively checked.
- Reinstallation from the same preview package was reported successful, with the menu appearing automatically, AWDL UP and service running.

Remaining: active standard-user and inactive administrator authorization tests, sustained energy measurements, broader sleep/wake and network coverage, recovery fault injection on a disposable machine, additional hardware/OS coverage and final release review. Do not deliberately interrupt an installation on a production Mac.

## On-demand diagnostics

For v0.3.3 and later, open the menu and hold Option (⌥) to reveal Copy Diagnostics in place of Open Project, then select it. Earlier versions show Copy Diagnostics directly. Compare reported interface and AWDL flag with `awdlctl status` and `route -n get` for the local gateway; confirm no raw log, usernames, IP addresses or hardware identifiers appear. Check with wired and Wi-Fi connections and with the service stopped. No extra recurring collection should occur.

## v0.3.1 lifecycle acceptance (pending)

CI checks non-root CLI start/stop denial, the original mode parser, shell syntax, both architectures and package structure. It does not perform a privileged stop/start on the runner. On the test Mac, upgrade from running v0.3.0; set Block, select Quit AWDL Manager, authorize, verify no daemon or menu process, no system job and AWDL UP. Reopen from Applications, authorize, verify a single running daemon and menu, saved Block and AWDL DOWN. Cancel authorization on quit: verify the menu remains and no stop occurs. Test reboot after quit with login startup enabled, then confirm Automatic on Ethernet/Wi-Fi. Test Start Service retry after cancellation if needed. Verify upgrades with the daemon running and uninstall after full quit. Record observations, not assumed outcomes.

### Observed v0.3.1 upgrade preparation failure

An attempted v0.3.0 to v0.3.1 upgrade aborted in preinstall while stopping the menu. The old package receipt and saved mode remained, the backup existed, both processes were absent, and AWDL was UP. The exact failing sub-operation is not established. Subsequent code checks actual launchd registration after bootout, adds diagnostic messages, and resumes unchanged services on pre-payload failure instead of rewriting files via the payload recovery script. On December 7, 2026, the tester successfully ran manual recovery: v0.3.0 receipt and auto mode remained, both processes ran, and AWDL was UP. A second attempt was refused because the recovery backup still existed. After archiving it, the tester reported successful overlay installation of build `4269d8d` (CI run [47781485056](https://github.com/yfsfan/AWDL-Manager/actions/runs/47781485056)); the screenshot showed Quit AWDL Manager, Ethernet, AWDL Enabled and Service Running. This establishes the observed upgrade, not the full quit/reopen lifecycle or automatic failure recovery. The exact original stop failure is not established.

## v0.3.2 icon visibility acceptance (initial observation)

CI builds both architectures and validates the localized strings, script syntax and package structure; it does not test GUI reopen events on a physical Mac. Upgrade a running v0.3.1 PKG installation. Select Hide Menu Bar Icon, cancel once, then confirm; verify the icon disappears without requesting administrator authorization and both original processes remain. In Automatic mode, unplug/reconnect a wired adapter with the icon hidden; the daemon should continue applying its normal policy. Open AWDL Manager from Applications (or Spotlight); verify the icon returns, the existing GUI and daemon remain single instances, and the saved mode is unchanged. Hide again, reboot with login enabled and window restoration disabled; verify the icon stays hidden while the service starts. Reopen to recover the icon. Verify the existing Quit action still stops the service and does not become equivalent to Hide. Record observed behavior only. The README now displays a real v0.3.2 screenshot showing the visible menu and Hide Menu Bar Icon option; it is not evidence of all remaining lifecycle tests.

### Observed December 14, 2026

The tester installed v0.3.2 from CI run [49313267592](https://github.com/yfsfan/AWDL-Manager/actions/runs/49313267592), build `cff7daa`, and reported good initial results. The supplied Activity Monitor screenshot shows no AWDL menu bar icon and both processes present: menu 25.8 MB, 3 threads; root daemon 3.1 MB, 2 threads. The sum of displayed memory values is 28.9 MB (not a measured total physical footprint or energy consumption). This supports successful installation and initial hidden operation. It does not independently establish network switching, exact AWDL state, reopening, login persistence, cancellation or full quit behavior. Those checks remain open; no new code changes were made after the tested build, only documentation.

## v0.3.3 menu settings acceptance (pending)

CI tests the launchctl override parser with enabled/disabled, old true/false values, absent and similarly named labels, malformed/duplicate target state and failed-format samples. It builds both architectures and verifies package checksums. It does not test actual GUI interaction or change the runner's login settings. On the test Mac, upgrade a healthy running v0.3.2 install. Toggle Show Mode in Menu Bar both ways and verify the icon text and saved preference; toggle Start Menu at Login off/on and verify the exact override with `launchctl print-disabled gui/$(id -u)`; the current menu and system daemon should continue running. Reopen the menu to verify the confirmed setting, restore the original preference, and use ordinary daily login to verify behavior. Verify native checkmark visibility, keyboard selection and accessibility if available. Check Hide Menu Bar Icon and reopen once. Retain the v0.3.2 screenshot until a new real screenshot is supplied. Do not claim full compatibility based on CI or a single Mac.

### Initial v0.3.3 interface feedback

The tester installed the first v0.3.3 preview and supplied screenshots showing native switches, a successful change of the menu-bar mode text, and a right-position login switch. The regular switches were visually oversized for the menu rows and both states appeared gray. Actual login execution or toggle read-back was not independently demonstrated by the screenshots. The next preview uses the small native switch and its intrinsic dimensions, with an accent-color checkmark for a confirmed ON state. It does not force app activation or modify the menu host window to change native switch tint. Visual size, color indicator, click interaction and state verification still require real-machine acceptance.

### Experimental native switch accent color

The following preview removes the extra accent checkmark and experimentally calls `becomeKey()` on the menu host when a switch row attaches. Apple's NSWindow documentation explicitly says never to invoke this callback directly; the experiment is not a supported compatibility solution and must not be treated as release-ready simply because it compiles or looks correct on one Mac. No explicit application activation, window ordering, timers, or daemon changes are introduced. Check compact sizing, ON/OFF color, menu tracking and whether the frontmost app retains focus after dismissing the menu. If any regression occurs, revert to a supported native checkbox or other supported UI approach. The prior compact-switch implementation is retained in Git history.

### Final v0.3.3 menu direction

On December 15, 2026, the tester supplied a screenshot showing that the experimental `becomeKey()` build displayed blue ON switches. The switches remained visually large, and the tester preferred reconsidering the approach in light of Apple's documented restriction. The experiment is withdrawn: both settings now use ordinary independent checked NSMenuItems, with the same existing detail preference and verified launchd login override. No custom switch views, window callback invocation or accessibility-specific control fallback remain. The previous screenshot documents the experiment only, not the final UI. Final acceptance: toggle each item, reopen the menu and confirm that the checkmark appears/disappears, the mode label follows the preference, and login setting read-back agrees with launchctl. Confirm the daemon remains running. Do not repeat unrelated core tests unless a regression appears.

### Checked menu preview and final diagnostic alternate

On December 15, 2026, the tester installed the checked-menu preview (CI build `a567c5c`) and reported satisfaction with the layout. The screenshots show the combined Start Menu at Login item checked, Automatic mode, Ethernet en9, AWDL UP, the service running, and a successful v0.3.3 diagnostic clipboard report with the expected fields. The login override was reported as not explicitly disabled. This confirms initial installation, the displayed menu and diagnostic output, not independent off/on login verification or future login execution. The final preview uses adjacent NSMenuItem alternate items with Option modifier, leaving Open Project visible normally. Check that holding Option replaces it with Copy Diagnostics, releasing Option restores Open Project, and selecting the alternate copies the existing report. Confirm Open Project still opens the repository. The final alternate interaction remains unverified on a physical Mac. No new listener, timer, background process or diagnostic collection is added.

### Final preview acceptance — December 15, 2026

The tester installed the successful artifact from CI run [49518837198](https://github.com/yfsfan/AWDL-Manager/actions/runs/49518837198), source commit `3a344b4a7e8be637ec31067e3ed8df4bbee22a6f`, and reported good initial results and approved publication. The real screenshot shows Ethernet en9, Automatic, AWDL Enabled/UP, Service Running, Start Menu at Login checked, and Open Project without a visible Copy Diagnostics item. It replaces the older README screenshot. The report supports successful installation and acceptance of the visible layout, but does not independently establish the Option alternate's full interaction, off/on login read-back or future login execution. Those details remain open. Publication uses the accepted artifact rather than a repeat macOS compilation. Source and packaging files are unchanged after the accepted build; documentation and the publication workflow may differ.

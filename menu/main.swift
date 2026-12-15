import AppKit
import Darwin

private let ctl = "/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl"
private let modePath = "/Library/PrivilegedHelperTools/io.github.awdlmanager/mode"
private let agent = "io.github.awdlmanager.menu"
private let service = "system/io.github.awdlmanager"
private let hiddenPreference = "HideMenuBarIcon"
private let isLoginAgent = ProcessInfo.processInfo.environment["XPC_SERVICE_NAME"] == agent
private func revealNotification(_ pid: pid_t) -> Notification.Name {
    Notification.Name(agent + ".reveal." + String(pid))
}
private func L(_ key: String) -> String { NSLocalizedString(key, comment: "") }

private enum Mode: String, CaseIterable {
    case auto, block, allow
    var title: String {
        switch self {
        case .auto: return L("Automatic")
        case .block: return L("Block AWDL")
        case .allow: return L("Allow AWDL")
        }
    }
}
private func awdlUp() -> Bool? {
    var head: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&head) == 0 else { return nil }
    defer { if let head = head { freeifaddrs(head) } }
    var item = head
    while let p = item {
        if String(cString: p.pointee.ifa_name) == "awdl0" {
            return (p.pointee.ifa_flags & UInt32(IFF_UP)) != 0
        }
        item = p.pointee.ifa_next
    }
    return nil
}
private func savedMode() -> Mode? {
    guard let data = try? String(contentsOfFile: modePath, encoding: .utf8) else { return nil }
    return Mode(rawValue: data.trimmingCharacters(in: .whitespacesAndNewlines))
}


// A compact, borderless monogram. The optional mode label is drawn into
// the same template image, so both share opacity, appearance and alignment.
private func monogram(_ up: Bool?, label: String? = nil) -> NSImage {
    let alpha: CGFloat = up == false ? 0.48 : 1.0
    let color = NSColor.black.withAlphaComponent(alpha)
    let labelAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.menuBarFont(ofSize: 0),
        .foregroundColor: color
    ]
    let labelSize = label.map { ($0 as NSString).size(withAttributes: labelAttrs) } ?? .zero
    let width: CGFloat = label == nil ? 19 : 22 + ceil(labelSize.width)
    let image = NSImage(size: NSSize(width: width, height: 19), flipped: false) { _ in
        let glyphs: [(String, CGFloat, CGFloat, CGFloat)] = up == nil
            ? [("A", 4.75, 13.75, 9), ("W", 14.25, 13.75, 9), ("?", 9.5, 4.75, 10)]
            : [("A", 4.75, 13.75, 9), ("W", 14.25, 13.75, 9), ("D", 4.75, 4.75, 9), ("L", 14.25, 4.75, 9)]
        for (letter, x, y, fontSize) in glyphs {
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.monospacedSystemFont(ofSize: fontSize, weight: .bold),
                .foregroundColor: color
            ]
            let s = letter as NSString
            let size = s.size(withAttributes: attrs)
            s.draw(at: NSPoint(x: x - size.width / 2, y: y - size.height / 2), withAttributes: attrs)
        }
        if let label = label {
            (label as NSString).draw(at: NSPoint(x: 22, y: (19 - labelSize.height) / 2), withAttributes: labelAttrs)
        }
        return true
    }
    image.isTemplate = true
    return image
}
private let enabledIcon = monogram(true)
private let disabledIcon = monogram(false)
private let unknownIcon = monogram(nil)
// Construct each combined template once. English short tokens are intentional
// even in localized menus; full localized mode names remain in the tooltip.
private let detailedIcons: [String: [NSImage]] = {
    var images: [String: [NSImage]] = [:]
    for label in ["auto", "block", "allow", "?"] {
        images[label] = [monogram(true, label: label), monogram(false, label: label), monogram(nil, label: label)]
    }
    return images
}()
private let helper = "/Library/PrivilegedHelperTools/io.github.awdlmanager/awdl-manager"
private let daemonPlist = "/Library/LaunchDaemons/io.github.awdlmanager.plist"
private func networkArguments() -> [String] {
    guard let data = try? Data(contentsOf: URL(fileURLWithPath: daemonPlist)),
          let dict = (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)) as? [String: Any],
          let args = dict["ProgramArguments"] as? [String],
          args.count == 4 else { return ["--inspect-network"] }
    return ["--inspect-network"] + Array(args.dropFirst())
}

// A single read-only status strip: three native columns, no buttons,
// no independent timers or custom rendering loop.
private final class StatusColumn: NSView {
    private let glyph = NSImageView()
    private let heading = NSTextField(labelWithString: "")
    private let value = NSTextField(labelWithString: "")
    private let detail = NSTextField(labelWithString: "")
    init(_ title: String, x: CGFloat) {
        super.init(frame: NSRect(x: x, y: 0, width: 100, height: 84))
        glyph.frame = NSRect(x: 38, y: 52, width: 24, height: 24)
        glyph.imageScaling = .scaleProportionallyDown
        addSubview(glyph)
        for (label, y, font, color) in [
            (heading, CGFloat(36), NSFont.systemFont(ofSize: 10), NSColor.secondaryLabelColor),
            (value, CGFloat(18), NSFont.systemFont(ofSize: 12, weight: .medium), NSColor.labelColor),
            (detail, CGFloat(3), NSFont.systemFont(ofSize: 10), NSColor.secondaryLabelColor)
        ] {
            label.font = font
            label.textColor = color
            label.alignment = .center
            label.lineBreakMode = .byTruncatingTail
            label.frame = NSRect(x: 2, y: y, width: 96, height: 16)
            addSubview(label)
        }
        heading.stringValue = title
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is unavailable") }
    func update(symbol: String, image: NSImage? = nil, value text: String, detail sub: String = "", tint: NSColor = .labelColor, accessibility: String) {
        glyph.image = image ?? NSImage(systemSymbolName: symbol, accessibilityDescription: accessibility)
        glyph.contentTintColor = tint
        value.stringValue = text
        detail.stringValue = sub
        toolTip = accessibility
        setAccessibilityLabel(accessibility)
    }
}
private final class StatusStrip: NSView {
    private let network = StatusColumn(L("Network"), x: 8)
    private let awdl = StatusColumn("AWDL", x: 108)
    private let service = StatusColumn(L("Service"), x: 208)
    init() {
        super.init(frame: NSRect(x: 0, y: 0, width: 316, height: 84))
        addSubview(network); addSubview(awdl); addSubview(service)
        setNetwork(kind: "unknown", iface: "")
        setAWDL(nil)
        setService(nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is unavailable") }
    func setNetwork(kind: String, iface: String) {
        let symbol = kind == "wifi" ? "wifi" : (kind == "wired" ? "cable.connector" : "questionmark.circle")
        let value = kind == "wifi" ? "Wi-Fi" : (kind == "wired" ? L("Ethernet") : L("Unknown"))
        network.update(symbol: symbol, value: value, detail: iface == "-" ? "" : iface, accessibility: L("Network") + ": " + value + " " + iface)
    }
    func setAWDL(_ up: Bool?) {
        let image = up == true ? enabledIcon : (up == false ? disabledIcon : unknownIcon)
        let value = up == true ? L("Enabled") : (up == false ? L("Disabled") : L("Unknown"))
        awdl.update(symbol: "", image: image, value: value, detail: up == true ? "UP" : (up == false ? "DOWN" : ""), accessibility: "AWDL: " + value)
    }
    func setService(_ running: Bool?) {
        let value = running == true ? L("Running") : (running == false ? L("Unavailable") : L("Checking…"))
        service.update(symbol: running == true ? "checkmark.circle" : (running == false ? "exclamationmark.circle" : "ellipsis.circle"), value: value, tint: running == true ? .systemGreen : .labelColor, accessibility: L("Service") + ": " + value)
    }
}

// The system draws and animates the switch. No custom glass or animation.
// Standard menu actions remain available for keyboard selection.
private final class SwitchRow: NSView {
    private let label: NSTextField
    let control = NSSwitch()
    private let indicator = NSImageView()
    private let title: String
    init(_ title: String, width: CGFloat) {
        self.title = title
        label = NSTextField(labelWithString: title)
        super.init(frame: NSRect(x: 0, y: 0, width: width, height: 24))
        autoresizingMask = [.width]

        // Use the system's compact control size and natural dimensions,
        // rather than squeezing a regular switch into a fixed rectangle.
        control.controlSize = .small
        control.sizeToFit()
        let natural = control.intrinsicContentSize
        let w = natural.width > 0 ? natural.width : 32
        let h = natural.height > 0 ? natural.height : 18
        let x = width - 20 - w
        control.frame = NSRect(x: x, y: (24 - h) / 2, width: w, height: h)
        control.autoresizingMask = [.minXMargin]
        control.setAccessibilityLabel(title)
        control.isContinuous = false

        label.font = NSFont.menuFont(ofSize: 0)
        label.frame = NSRect(x: 30, y: 3, width: max(0, x - 40), height: 18)
        label.autoresizingMask = [.width]
        label.lineBreakMode = .byTruncatingTail
        label.setAccessibilityElement(false)
        addSubview(label)

        // NSMenu can host a non-key window, where AppKit draws even an ON
        // switch in gray. Use an independent system-accent checkmark rather
        // than activating the app, modifying menu windows or private APIs.
        indicator.frame = NSRect(x: 11, y: 6, width: 12, height: 12)
        indicator.image = NSImage(systemSymbolName: "checkmark", accessibilityDescription: nil)?
            .withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 10, weight: .semibold))
        indicator.imageScaling = .scaleProportionallyDown
        indicator.contentTintColor = .controlAccentColor
        indicator.setAccessibilityElement(false)
        indicator.isHidden = true
        addSubview(indicator)
        addSubview(control)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) is unavailable") }
    func display(_ state: Bool?, enabled: Bool, checking: Bool = false) {
        label.stringValue = state == nil ? title + " · " + L(checking ? "Checking…" : "Unknown") : title
        label.textColor = enabled ? .labelColor : .secondaryLabelColor
        control.isHidden = state == nil
        control.state = state == true ? .on : .off
        control.isEnabled = enabled && state != nil
        indicator.isHidden = state != true
        indicator.contentTintColor = enabled ? .controlAccentColor : .secondaryLabelColor
    }
}

final class MenuController: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var item: NSStatusItem!
    private let menu = NSMenu()
    private var timer: Timer?
    private var busy = false
    private var serviceBusy = false
    private let startItem = NSMenuItem(title: L("Start Service"), action: #selector(startService), keyEquivalent: "")
    private let quitItem = NSMenuItem(title: L("Quit AWDL Manager"), action: #selector(quit), keyEquivalent: "")
    private var copyingDiagnostics = false
    private var modeItems: [Mode: NSMenuItem] = [:]
    private let strip = StatusStrip()
    private let stripItem = NSMenuItem(title: "Status", action: nil, keyEquivalent: "")
    private var lastStripAWDL: Bool?
    private var stripAWDLInitialized = false
    private let detailItem = NSMenuItem(title: L("Show Mode in Menu Bar"), action: #selector(toggleDetail), keyEquivalent: "")
    private let loginItem = NSMenuItem(title: L("Start Menu at Login"), action: #selector(toggleLogin), keyEquivalent: "")
    private lazy var settingsWidth: CGFloat = {
        let font = NSFont.menuFont(ofSize: 0)
        let labels = [L("Show Mode in Menu Bar"), L("Start Menu at Login") + " · " + L("Checking…"), L("Start Menu at Login") + " · " + L("Unknown")]
        return max(316, ceil(labels.map { ($0 as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0) + 112)
    }()
    private lazy var detailRow = SwitchRow(L("Show Mode in Menu Bar"), width: settingsWidth)
    private lazy var loginRow = SwitchRow(L("Start Menu at Login"), width: settingsWidth)
    private var loginState: Bool?
    private var loginChecking = false
    private let hideItem = NSMenuItem(title: L("Hide Menu Bar Icon"), action: #selector(hideMenuBarIcon), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        // A login agent and a manually opened app must not both show a menu.
        let instances = NSRunningApplication.runningApplications(withBundleIdentifier: "io.github.awdlmanager.menu")
        if let existing = instances.first(where: { $0.processIdentifier != getpid() && $0.isFinishedLaunching }) {
            // LaunchServices normally sends the existing instance a reopen
            // event. If it launches another copy, request only UI visibility.
            if !isLoginAgent {
                DistributedNotificationCenter.default().postNotificationName(
                    revealNotification(existing.processIdentifier), object: nil,
                    userInfo: nil, deliverImmediately: true)
            }
            NSApp.terminate(nil)
            return
        }
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.menu = menu
        menu.delegate = self
        stripItem.isEnabled = false
        stripItem.view = strip
        menu.addItem(stripItem)
        menu.addItem(.separator())
        for mode in Mode.allCases {
            let m = NSMenuItem(title: mode.title, action: #selector(changeMode(_:)), keyEquivalent: "")
            m.target = self
            m.representedObject = mode.rawValue
            modeItems[mode] = m
            menu.addItem(m)
        }
        menu.addItem(.separator())
        detailItem.target = self
        detailRow.control.target = self
        detailRow.control.action = #selector(toggleDetail)
        menu.addItem(detailItem)
        loginItem.target = self
        loginRow.control.target = self
        loginRow.control.action = #selector(toggleLogin)
        loginItem.toolTip = L("Applies on next login. The system service is unchanged.")
        loginRow.toolTip = loginItem.toolTip
        menu.addItem(loginItem)
        hideItem.target = self
        menu.addItem(hideItem)
        configureSettingsViews()
        updateLoginDisplay()
        menu.addItem(.separator())
        add(L("Copy Diagnostics"), #selector(copyDiagnostics))
        add(L("Open Project"), #selector(openProject))
        startItem.target = self
        startItem.isHidden = true
        menu.addItem(startItem)
        quitItem.target = self
        menu.addItem(quitItem)
        menu.autoenablesItems = false
        DistributedNotificationCenter.default().addObserver(
            self, selector: #selector(receiveReveal(_:)),
            name: revealNotification(getpid()), object: nil,
            suspensionBehavior: .deliverImmediately)
        // Login/installer starts preserve the user's visibility preference.
        // A fresh manual launch must always offer a way back to the menu.
        if !isLoginAgent { UserDefaults.standard.set(false, forKey: hiddenPreference) }
        item.isVisible = !UserDefaults.standard.bool(forKey: hiddenPreference)
        if item.isVisible {
            startRefreshTimer()
            readLoginState()
        }
        checkStartupService()
    }
    private func startRefreshTimer() {
        refresh()
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in self?.refresh() }
        timer?.tolerance = 1
    }
    private func revealMenuBarIcon() {
        guard let item = item else { return }
        UserDefaults.standard.set(false, forKey: hiddenPreference)
        NSApp.setActivationPolicy(.accessory)
        item.isVisible = true
        startRefreshTimer()
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        revealMenuBarIcon()
        return false
    }
    @objc private func receiveReveal(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in self?.revealMenuBarIcon() }
    }
    @objc private func hideMenuBarIcon() {
        guard !busy, !serviceBusy, !copyingDiagnostics else { return }
        let confirmation = NSAlert()
        confirmation.messageText = L("Hide Menu Bar Icon")
        confirmation.informativeText = L("AWDL Manager will keep running. Open it from Applications to show the icon again.")
        confirmation.addButton(withTitle: L("Hide"))
        confirmation.addButton(withTitle: L("Cancel"))
        NSApp.activate(ignoringOtherApps: true)
        guard confirmation.runModal() == .alertFirstButtonReturn else { return }
        UserDefaults.standard.set(true, forKey: hiddenPreference)
        timer?.invalidate()
        timer = nil
        item.isVisible = false
    }
    private func add(_ title: String, _ action: Selector) {
        let m = NSMenuItem(title: title, action: action, keyEquivalent: "")
        m.target = self
        menu.addItem(m)
    }
    private func refresh() {
        guard item.isVisible else { return }
        let up = awdlUp()
        let mode = savedMode()
        let detail = UserDefaults.standard.bool(forKey: "ShowDetailedMenuBar")
        item.length = detail ? NSStatusItem.variableLength : NSStatusItem.squareLength
        let index = up == nil ? 2 : (up == true ? 0 : 1)
        let compact = up == true ? enabledIcon : (up == false ? disabledIcon : unknownIcon)
        item.button?.title = ""
        item.button?.imagePosition = .imageOnly
        item.button?.image = detail ? (detailedIcons[mode?.rawValue ?? "?"]?[index] ?? compact) : compact
        detailItem.state = detail ? .on : .off
        detailRow.display(detail, enabled: true)
        if !stripAWDLInitialized || lastStripAWDL != up {
            strip.setAWDL(up)
            lastStripAWDL = up
            stripAWDLInitialized = true
        }
        let statusText = up == nil ? L("AWDL: Unknown") : (up == true ? L("AWDL: Enabled") : L("AWDL: Disabled"))
        let description = statusText + " · " + (mode?.title ?? L("Unknown"))
        item.button?.toolTip = description
        item.button?.setAccessibilityLabel(description)
        for (key, m) in modeItems {
            m.state = mode == key ? .on : .off
            m.isEnabled = !busy && !serviceBusy && mode != nil
        }
        startItem.isEnabled = !busy && !serviceBusy
        quitItem.isEnabled = !busy && !serviceBusy
        hideItem.isEnabled = !busy && !serviceBusy && !copyingDiagnostics
    }
    @objc private func toggleDetail() {
        UserDefaults.standard.set(!UserDefaults.standard.bool(forKey: "ShowDetailedMenuBar"), forKey: "ShowDetailedMenuBar")
        refresh()
    }
    // Custom menu views do not receive normal keyboard events. Prefer
    // ordinary checkmarks for users of VoiceOver or Switch Control.
    private func configureSettingsViews() {
        let nativeItems = NSWorkspace.shared.isVoiceOverEnabled || NSWorkspace.shared.isSwitchControlEnabled
        detailItem.view = nativeItems ? nil : detailRow
        loginItem.view = nativeItems ? nil : loginRow
    }
    func menuWillOpen(_ menu: NSMenu) {
        configureSettingsViews()
        refresh()
        readLoginState()
        strip.setNetwork(kind: "unknown", iface: "")
        run(helper, networkArguments()) { [weak self] code, output in
            let fields = output.split(whereSeparator: { $0.isWhitespace })
            guard let self = self else { return }
            guard code == 0, fields.count == 2 else { self.strip.setNetwork(kind: "unknown", iface: ""); return }
            self.strip.setNetwork(kind: String(fields[0]), iface: String(fields[1]))
        }
        strip.setService(nil)
        // This check is intentionally performed only when opening the menu.
        run("/bin/launchctl", ["print", service]) { [weak self] code, output in
            guard let self = self else { return }
            let running = code == 0 && output.contains("state = running")
            self.strip.setService(running)
            self.startItem.isHidden = running
        }
    }
    @objc private func changeMode(_ sender: NSMenuItem) {
        guard !busy, !serviceBusy, let raw = sender.representedObject as? String, let mode = Mode(rawValue: raw) else { return }
        busy = true
        refresh()
        run(helper, ["--request", mode.rawValue]) { [weak self] code, _ in
            guard let self = self else { return }
            self.busy = false
            self.refresh()
            if code != 0 { self.alert(L("Mode not changed"), L("Only the active administrator can change modes. Check the service, or use the sudo CLI.")) }
        }
    }
    private func updateLoginDisplay() {
        let enabled = loginState != nil && !loginChecking
        loginItem.state = loginState.map { $0 ? NSControl.StateValue.on : .off } ?? .mixed
        loginItem.isEnabled = enabled
        loginItem.title = loginState == nil ? L("Start Menu at Login") + " · " + L(loginChecking ? "Checking…" : "Unknown") : L("Start Menu at Login")
        loginRow.display(loginState, enabled: enabled, checking: loginChecking)
    }
    private func queryLogin(_ completion: @escaping (Bool?) -> Void) {
        run("/bin/launchctl", ["print-disabled", "gui/\(getuid())"]) { code, output in
            // If the installed definition is missing or no longer has its
            // expected defaults, do not infer an enabled login setting.
            let url = URL(fileURLWithPath: "/Library/LaunchAgents/\(agent).plist")
            let data = try? Data(contentsOf: url)
            let plist = data.flatMap { (try? PropertyListSerialization.propertyList(from: $0, options: [], format: nil)) as? [String: Any] }
            guard code == 0, let plist = plist,
                  plist["Label"] as? String == agent,
                  plist["RunAtLoad"] as? Bool == true,
                  (plist["Disabled"] as? Bool ?? false) == false else {
                completion(nil); return
            }
            completion(menuLoginOverride(output, label: agent))
        }
    }
    private func readLoginState() {
        guard !loginChecking else { return }
        loginChecking = true
        updateLoginDisplay()
        queryLogin { [weak self] value in
            guard let self = self else { return }
            self.loginState = value
            self.loginChecking = false
            self.updateLoginDisplay()
        }
    }
    @objc private func toggleLogin() {
        guard !loginChecking, let previous = loginState else {
            updateLoginDisplay()
            return
        }
        let desired = !previous
        loginChecking = true
        // Keep the confirmed state until launchctl has been read back.
        updateLoginDisplay()
        let target = "gui/\(getuid())/\(agent)"
        run("/bin/launchctl", [desired ? "enable" : "disable", target]) { [weak self] code, _ in
            guard let self = self else { return }
            self.queryLogin { [weak self] actual in
                guard let self = self else { return }
                self.loginState = actual
                self.loginChecking = false
                self.updateLoginDisplay()
                if code != 0 || actual != desired {
                    self.menu.cancelTracking()
                    self.alert(L("Login setting not changed"), L("Check your macOS login items settings."))
                }
            }
        }
    }
    private func run(_ path: String, _ args: [String], completion: @escaping (Int32, String) -> Void) {
        DispatchQueue.global(qos: .utility).async {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: path)
            p.arguments = args
            let pipe = Pipe()
            p.standardOutput = pipe
            p.standardError = FileHandle.nullDevice
            do {
                try p.run()
                let data = pipe.fileHandleForReading.readDataToEndOfFile()
                p.waitUntilExit()
                let output = String(decoding: data, as: UTF8.self)
                DispatchQueue.main.async { completion(p.terminationStatus, output) }
            } catch {
                DispatchQueue.main.async { completion(-1, "") }
            }
        }
    }
    private func alert(_ message: String, _ detail: String) {
        let a = NSAlert()
        a.messageText = message
        a.informativeText = detail
        a.addButton(withTitle: L("OK"))
        NSApp.activate(ignoringOtherApps: true)
        a.runModal()
    }
    // On demand only; do not copy raw launchctl output, logs, usernames,
    // addresses, hardware IDs, or other potentially identifying details.
    @objc private func copyDiagnostics() {
        guard !copyingDiagnostics else { return }
        copyingDiagnostics = true
        run(helper, networkArguments()) { [weak self] code, output in
            guard let self = self else { return }
            let fields = output.split(whereSeparator: { $0.isWhitespace })
            var network = "Unknown"
            if code == 0, fields.count == 2 {
                let kind = fields[0] == "wifi" ? "Wi-Fi" : (fields[0] == "wired" ? "Ethernet" : "Unknown")
                let iface = String(fields[1])
                if iface.range(of: #"^[a-zA-Z][a-zA-Z0-9]{0,14}$"#, options: .regularExpression) != nil {
                    network = kind + " (" + iface + ")"
                } else {
                    network = kind
                }
            }
            self.run("/bin/launchctl", ["print", service]) { [weak self] serviceCode, serviceOutput in
                guard let self = self else { return }
                let serviceState = serviceCode == 0 && serviceOutput.contains("state = running") ? "Running" : "Unavailable"
                self.run("/bin/launchctl", ["print-disabled", "gui/\(getuid())"]) { [weak self] loginCode, loginOutput in
                    guard let self = self else { return }
                    self.copyingDiagnostics = false
                    let preference = loginCode == 0 ? menuLoginOverride(loginOutput, label: agent) : nil
                    let loginState = preference == true ? "Not explicitly disabled" : (preference == false ? "Disabled" : "Unknown")
                    let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "Unknown"
                    let os = ProcessInfo.processInfo.operatingSystemVersion
                    #if arch(arm64)
                    let architecture = "arm64"
                    #else
                    let architecture = "x86_64"
                    #endif
                    let up = awdlUp()
                    let report = [
                        "AWDL Manager Diagnostics",
                        "Version: \(version)",
                        "macOS: \(os.majorVersion).\(os.minorVersion).\(os.patchVersion)",
                        "Process architecture: \(architecture)",
                        "Network: \(network)",
                        "Mode: \(savedMode()?.rawValue ?? "unknown")",
                        "AWDL: \(up == nil ? "Unknown" : (up == true ? "UP" : "DOWN"))",
                        "Service: \(serviceState)",
                        "Menu login override: \(loginState)"
                    ].joined(separator: "\n")
                    let board = NSPasteboard.general
                    board.clearContents()
                    if board.setString(report, forType: .string) {
                        self.alert(L("Diagnostics copied"), L("Review the report before sharing it."))
                    } else {
                        self.alert(L("Diagnostics not copied"), L("Please try again."))
                    }
                }
            }
        }
    }
    @objc private func openProject() {
        if let url = URL(string: "https://github.com/yfsfan/AWDL-Manager") { NSWorkspace.shared.open(url) }
    }
    // Only explicit Quit and reopening a stopped installation request OS
    // administrator authorization. The mode socket remains unchanged.
    // Never call this from applicationWillTerminate (logout/upgrade).
    private func lifecycle(_ start: Bool, completion: @escaping (Bool) -> Void) {
        let verb = start ? "start" : "stop"
        let script = "do shell script \"'"+ctl+"' "+verb+"\" with administrator privileges"
        run("/usr/bin/osascript", ["-e", script]) { code, _ in completion(code == 0) }
    }
    private func checkStartupService() {
        run("/bin/launchctl", ["print", service]) { [weak self] code, output in
            guard let self = self else { return }
            let running = code == 0 && output.contains("state = running")
            self.strip.setService(running)
            self.startItem.isHidden = running
            // Do not prompt automatically from a launchd login agent, which
            // may start before the system service. Manual launch can resume.
            if code != 0 && !isLoginAgent {
                self.startService()
            }
        }
    }
    @objc private func startService() {
        guard !busy, !serviceBusy else { return }
        serviceBusy = true
        refresh()
        lifecycle(true) { [weak self] ok in
            guard let self = self else { return }
            self.serviceBusy = false
            self.startItem.isHidden = ok
            self.strip.setService(ok)
            self.refresh()
            if !ok { self.alert(L("Service not started"), L("Authorization was cancelled or the service could not start. Try Start Service again.")) }
        }
    }
    @objc private func quit() {
        guard !busy, !serviceBusy else { return }
        serviceBusy = true
        refresh()
        lifecycle(false) { [weak self] ok in
            guard let self = self else { return }
            self.serviceBusy = false
            if ok { NSApp.terminate(nil) }
            else {
                self.refresh()
                self.alert(L("AWDL Manager not closed"), L("Authorization was cancelled or stopping the service or restoring AWDL failed. Check the status and try again."))
            }
        }
    }
    func applicationWillTerminate(_ notification: Notification) {
        timer?.invalidate()
        DistributedNotificationCenter.default().removeObserver(self)
    }
}
let app = NSApplication.shared
let controller = MenuController()
app.delegate = controller
app.setActivationPolicy(.accessory)
app.run()

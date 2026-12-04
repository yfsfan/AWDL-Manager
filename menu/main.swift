import AppKit
import Darwin

private let ctl = "/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl"
private let modePath = "/Library/PrivilegedHelperTools/io.github.awdlmanager/mode"
private let agent = "io.github.awdlmanager.menu"
private let service = "system/io.github.awdlmanager"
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
    // Fixed strings only; no user input, shell substitution or arbitrary arguments.
    var script: String {
        switch self {
        case .auto: return "do shell script \"/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl auto\" with administrator privileges"
        case .block: return "do shell script \"/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl block\" with administrator privileges"
        case .allow: return "do shell script \"/Library/PrivilegedHelperTools/io.github.awdlmanager/awdlctl allow\" with administrator privileges"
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


// A compact, borderless, two-by-two monogram. Template images adapt to
// menu-bar appearance; filled/dim/outline glyphs distinguish all three states.
private func monogram(_ up: Bool?) -> NSImage {
    let image = NSImage(size: NSSize(width: 19, height: 19), flipped: false) { _ in
        let weight: NSFont.Weight = up == nil ? .heavy : .bold
        let font = NSFont.monospacedSystemFont(ofSize: 9.0, weight: weight)
        let alpha: CGFloat = up == false ? 0.48 : 1.0
        var attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.black.withAlphaComponent(alpha)]
        if up == nil {
            // A positive strokeWidth draws the glyph outline only, with a
            // transparent interior. 5% of 9 pt = 0.45 pt (Retina ~1 pixel).
            attrs[.strokeColor] = NSColor.black
            attrs[.strokeWidth] = 5.0
        }
        for (letter, x, y) in [("A", 4.75, 13.75), ("W", 14.25, 13.75), ("D", 4.75, 4.75), ("L", 14.25, 4.75)] {
            let s = letter as NSString
            let size = s.size(withAttributes: attrs)
            s.draw(at: NSPoint(x: x - size.width / 2, y: y - size.height / 2), withAttributes: attrs)
        }
        return true
    }
    image.isTemplate = true
    return image
}
private let enabledIcon = monogram(true)
private let disabledIcon = monogram(false)
private let unknownIcon = monogram(nil)
private let helper = "/Library/PrivilegedHelperTools/io.github.awdlmanager/awdl-manager"
private let daemonPlist = "/Library/LaunchDaemons/io.github.awdlmanager.plist"
private func networkArguments() -> [String] {
    guard let data = try? Data(contentsOf: URL(fileURLWithPath: daemonPlist)),
          let dict = (try? PropertyListSerialization.propertyList(from: data, options: [], format: nil)) as? [String: Any],
          let args = dict["ProgramArguments"] as? [String],
          args.count == 4 else { return ["--inspect-network"] }
    return ["--inspect-network"] + Array(args.dropFirst())
}

final class MenuController: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var item: NSStatusItem!
    private let menu = NSMenu()
    private var timer: Timer?
    private var busy = false
    private var modeItems: [Mode: NSMenuItem] = [:]
    private let status = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let serviceStatus = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let networkStatus = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let detailItem = NSMenuItem(title: L("Show Mode in Menu Bar"), action: #selector(toggleDetail), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        // A login agent and a manually opened app must not both show a menu.
        let instances = NSRunningApplication.runningApplications(withBundleIdentifier: "io.github.awdlmanager.menu")
        if instances.contains(where: { $0.processIdentifier != getpid() && $0.isFinishedLaunching }) {
            NSApp.terminate(nil)
            return
        }
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.menu = menu
        menu.delegate = self
        status.isEnabled = false
        serviceStatus.isEnabled = false
        networkStatus.isEnabled = false
        networkStatus.title = L("Network: Unknown")
        menu.addItem(networkStatus)
        menu.addItem(status)
        menu.addItem(serviceStatus)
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
        menu.addItem(detailItem)
        add(L("Enable Menu at Login"), #selector(enableLogin))
        add(L("Disable Menu at Login"), #selector(disableLogin))
        menu.addItem(.separator())
        add(L("Open Project"), #selector(openProject))
        add(L("Quit Menu (Keep Service)"), #selector(quit))
        menu.autoenablesItems = false
        refresh()
        timer = Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { [weak self] _ in self?.refresh() }
        timer?.tolerance = 1
    }
    private func add(_ title: String, _ action: Selector) {
        let m = NSMenuItem(title: title, action: action, keyEquivalent: "")
        m.target = self
        menu.addItem(m)
    }
    private func refresh() {
        let up = awdlUp()
        let mode = savedMode()
        let detail = UserDefaults.standard.bool(forKey: "ShowDetailedMenuBar")
        item.length = detail ? NSStatusItem.variableLength : NSStatusItem.squareLength
        item.button?.image = up == true ? enabledIcon : (up == false ? disabledIcon : unknownIcon)
        item.button?.imagePosition = detail ? .imageLeading : .imageOnly
        item.button?.title = detail ? (up == true ? "↑" : (up == false ? "↓" : "?")) + " " + (mode?.title ?? L("Unknown")) : ""
        detailItem.state = detail ? .on : .off
        status.title = up == nil ? L("AWDL: Unknown") : (up == true ? L("AWDL: Enabled") : L("AWDL: Disabled"))
        let description = status.title + " · " + (mode?.title ?? L("Unknown"))
        item.button?.toolTip = description
        item.button?.setAccessibilityLabel(description)
        for (key, m) in modeItems {
            m.state = mode == key ? .on : .off
            m.isEnabled = !busy && mode != nil
        }
    }
    @objc private func toggleDetail() {
        UserDefaults.standard.set(!UserDefaults.standard.bool(forKey: "ShowDetailedMenuBar"), forKey: "ShowDetailedMenuBar")
        refresh()
    }
    func menuWillOpen(_ menu: NSMenu) {
        refresh()
        networkStatus.title = L("Checking network…")
        run(helper, networkArguments()) { [weak self] code, output in
            let fields = output.split(whereSeparator: { $0.isWhitespace })
            guard code == 0, fields.count == 2 else { self?.networkStatus.title = L("Network: Unknown"); return }
            let type = fields[0] == "wifi" ? L("Network: Wi-Fi") : (fields[0] == "wired" ? L("Network: Ethernet") : L("Network: Unknown"))
            self?.networkStatus.title = type + (fields[1] == "-" ? "" : " · " + String(fields[1]))
        }
        serviceStatus.title = L("Checking service…")
        // This check is intentionally performed only when opening the menu.
        run("/bin/launchctl", ["print", service]) { [weak self] code, output in
            self?.serviceStatus.title = code == 0 && output.contains("state = running")
                ? L("Service: Running") : L("Service: Unavailable")
        }
    }
    @objc private func changeMode(_ sender: NSMenuItem) {
        guard !busy, let raw = sender.representedObject as? String, let mode = Mode(rawValue: raw) else { return }
        busy = true
        refresh()
        run("/usr/bin/osascript", ["-e", mode.script]) { [weak self] code, _ in
            guard let self = self else { return }
            self.busy = false
            self.refresh()
            if code != 0 { self.alert(L("Mode not changed"), L("Administrator approval was cancelled or the service is unavailable.")) }
        }
    }
    @objc private func enableLogin() { login(true) }
    @objc private func disableLogin() { login(false) }
    private func login(_ enabled: Bool) {
        let target = "gui/\(getuid())/\(agent)"
        run("/bin/launchctl", [enabled ? "enable" : "disable", target]) { [weak self] code, _ in
            if code == 0 {
                self?.alert(enabled ? L("Login startup enabled") : L("Login startup disabled"), L("Applies on next login. The system service is unchanged."))
            } else {
                self?.alert(L("Login setting not changed"), L("Check your macOS login items settings."))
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
    @objc private func openProject() {
        if let url = URL(string: "https://github.com/yfsfan/AWDL-Manager") { NSWorkspace.shared.open(url) }
    }
    @objc private func quit() { NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification: Notification) { timer?.invalidate() }
}
let app = NSApplication.shared
let controller = MenuController()
app.delegate = controller
app.setActivationPolicy(.accessory)
app.run()

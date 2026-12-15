import Foundation

// launchctl print-disabled is diagnostic text, not a stable API.
// Only accept a recognized dictionary and exact service label.
func menuLoginOverride(_ output: String, label: String) -> Bool? {
    var inside = false
    var closed = false
    var found: Bool?
    for raw in output.components(separatedBy: .newlines) {
        let line = raw.trimmingCharacters(in: .whitespaces)
        if line == "disabled services = {" {
            guard !inside && !closed else { return nil }
            inside = true
            continue
        }
        guard inside else { continue }
        if line == "}" { inside = false; closed = true; continue }
        let parts = line.components(separatedBy: "=>")
        guard parts.count == 2 else { return nil }
        let key = parts[0].trimmingCharacters(in: .whitespaces)
        guard key == "\"\(label)\"" || key == label else { continue }
        guard found == nil else { return nil }
        switch parts[1].trimmingCharacters(in: .whitespaces) {
        case "enabled", "false": found = true
        case "disabled", "true": found = false
        default: return nil
        }
    }
    guard closed && !inside else { return nil }
    // The installed LaunchAgent defaults to enabled.
    return found ?? true
}

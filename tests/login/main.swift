import Foundation
let label = "io.github.awdlmanager.menu"
func check(_ body: String, _ expected: Bool?) {
    let output = "disabled services = {\n" + body + "\n}"
    precondition(menuLoginOverride(output, label: label) == expected, output)
}
check("\"other\" => disabled", true)
check("\"\(label)\" => disabled", false)
check("\"\(label)\" => enabled", true)
check("\"\(label)\" => true", false)
check("\"\(label)\" => false", true)
check("\"\(label)-other\" => disabled", true)
check("\"\(label)\" => unknown", nil)
check("\"\(label)\" => disabled\n\"\(label)\" => enabled", nil)
precondition(menuLoginOverride("", label: label) == nil)
precondition(menuLoginOverride("disabled services = {\n\"\(label)\" => disabled", label: label) == nil)
precondition(menuLoginOverride("disabled services = {\n}", label: label) == true)
print("Login override parser tests passed")

import AppKit
import ApplicationServices

/// Dónde estaba el cursor al empezar a leer.
struct InsertTarget {
    let pid: pid_t
    let element: AXUIElement?
}

enum InsertResult { case inserted, changedTarget, blocked(String), unsupported, noPermission }

/// Escribe en el campo activo mediante Accesibilidad. Nunca pulsa Enviar ni toca el portapapeles por su cuenta.
enum TextInserter {
    static let blockedApps: Set<String> = ["com.apple.Terminal", "com.googlecode.iterm2", "dev.warp.Warp-Stable",
                                           "com.apple.keychainaccess", "com.1password.1password"]

    static var trusted: Bool { AXIsProcessTrusted() }

    static func promptTrust() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    static func captureTarget() -> InsertTarget? {
        guard let app = NSWorkspace.shared.frontmostApplication else { return nil }
        return InsertTarget(pid: app.processIdentifier, element: focusedElement())
    }

    static func focusedElement() -> AXUIElement? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(AXUIElementCreateSystemWide(), kAXFocusedUIElementAttribute as CFString, &value) == .success,
              let value, CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return (value as! AXUIElement)
    }

    static func insert(_ text: String, into target: InsertTarget) -> InsertResult {
        guard trusted else { return .noPermission }
        guard let app = NSWorkspace.shared.frontmostApplication, app.processIdentifier == target.pid,
              let el = focusedElement() else { return .changedTarget }
        if let original = target.element, !CFEqual(original, el) { return .changedTarget }
        if let bid = app.bundleIdentifier, blockedApps.contains(bid) { return .blocked("app protegida") }
        if stringAttribute(el, kAXSubroleAttribute) == (kAXSecureTextFieldSubrole as String) { return .blocked("campo de contraseña") }
        if let selected = stringAttribute(el, kAXSelectedTextAttribute), !selected.isEmpty { return .blocked("hay texto seleccionado") }

        var settable: DarwinBoolean = false
        guard AXUIElementIsAttributeSettable(el, kAXSelectedTextAttribute as CFString, &settable) == .success,
              settable.boolValue else { return .unsupported }
        return AXUIElementSetAttributeValue(el, kAXSelectedTextAttribute as CFString, text as CFString) == .success
            ? .inserted : .unsupported
    }

    private static func stringAttribute(_ el: AXUIElement, _ name: String) -> String? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(el, name as CFString, &value) == .success else { return nil }
        return value as? String
    }
}

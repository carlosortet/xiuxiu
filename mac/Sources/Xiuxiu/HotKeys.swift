import Carbon.HIToolbox
import Foundation

enum HotKeyID: UInt32 { case main = 1, alt1, alt2, alt3, cancel }

/// Atajos globales con Carbon: no necesitan vigilar el teclado del usuario.
final class HotKeys {
    static let shared = HotKeys()
    fileprivate var handler: ((HotKeyID) -> Void)?
    private var mainRef: EventHotKeyRef?
    private var draftRefs: [EventHotKeyRef] = []
    private let mods = UInt32(controlKey | optionKey)

    func install(_ handler: @escaping (HotKeyID) -> Void) {
        self.handler = handler
        var spec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, event, _ -> OSStatus in
            var hk = EventHotKeyID()
            GetEventParameter(event, EventParamName(kEventParamDirectObject), EventParamType(typeEventHotKeyID),
                              nil, MemoryLayout<EventHotKeyID>.size, nil, &hk)
            if let id = HotKeyID(rawValue: hk.id) {
                DispatchQueue.main.async { HotKeys.shared.handler?(id) }
            }
            return noErr
        }, 1, &spec, nil, nil)
        mainRef = register(.main, kVK_Space)
    }

    /// ⌃⌥1-3 y ⌃⌥X solo existen mientras Xiuxiu está leyendo o enseñando un borrador.
    func setSessionKeys(_ on: Bool) {
        if on {
            guard draftRefs.isEmpty else { return }
            draftRefs = [register(.alt1, kVK_ANSI_1), register(.alt2, kVK_ANSI_2),
                         register(.alt3, kVK_ANSI_3), register(.cancel, kVK_ANSI_X)].compactMap { $0 }
        } else {
            draftRefs.forEach { UnregisterEventHotKey($0) }
            draftRefs = []
        }
    }

    private func register(_ id: HotKeyID, _ key: Int) -> EventHotKeyRef? {
        var ref: EventHotKeyRef?
        let hid = EventHotKeyID(signature: OSType(0x5849_5558), id: id.rawValue) // "XIUX"
        RegisterEventHotKey(UInt32(key), mods, hid, GetApplicationEventTarget(), 0, &ref)
        return ref
    }
}

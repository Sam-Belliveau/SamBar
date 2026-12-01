import CoreGraphics

/// Synthesises a key press. Requires Accessibility access.
enum KeyComboPoster {
    static func post(_ combo: KeyCombo) {
        let source = CGEventSource(stateID: .hidSystemState)
        for isDown in [true, false] {
            let event = CGEvent(keyboardEventSource: source, virtualKey: combo.keyCode, keyDown: isDown)
            event?.flags = CGEventFlags(rawValue: combo.modifiers)
            event?.post(tap: .cghidEventTap)
        }
    }
}

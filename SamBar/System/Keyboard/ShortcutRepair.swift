import CoreGraphics

/// The default "Switch to Desktop N" shortcuts: ⌘1…⌘0, then ⌘⇧1…⌘⇧6.
///
/// macOS occasionally drops these bindings; settings has a button to restore them.
enum ShortcutRepair {
    private static let digitKeyCodes: [CGKeyCode] = [18, 19, 20, 21, 23, 22, 26, 28, 25, 29]
    private static let digits = Array("1234567890")
    private static let command: UInt64 = 1 << 20
    private static let shift: UInt64 = 1 << 17

    static func restoreDefaults() {
        let desktops = 1...MissionControlShortcuts.supportedDesktopCount
        let defaults = desktops.map { ($0, Optional(defaultShortcut(forDesktop: $0))) }
        MissionControlShortcuts.save(Dictionary(uniqueKeysWithValues: defaults))
    }

    static func defaultShortcut(forDesktop desktop: Int) -> KeyCombo {
        let digit = (desktop - 1) % 10
        let modifiers = desktop <= 10 ? command : command | shift
        return KeyCombo(keyCode: digitKeyCodes[digit], modifiers: modifiers, character: digits[digit])
    }
}

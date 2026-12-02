import CoreGraphics

/// A keyboard shortcut as macOS stores it in `com.apple.symbolichotkeys`.
struct KeyCombo: Sendable, Equatable, Hashable {
    let keyCode: CGKeyCode
    /// `NSEvent.ModifierFlags` raw bits, which are also valid `CGEventFlags` bits.
    let modifiers: UInt64
    /// The ASCII character the shortcut produces, if it has one.
    let character: Character?

    /// Apple's order for modifier symbols: Control, Option, Shift, Command.
    private static let symbolOrder: [(UInt64, String)] = [
        (1 << 18, "⌃"),
        (1 << 19, "⌥"),
        (1 << 17, "⇧"),
        (1 << 20, "⌘"),
    ]

    /// The same modifiers in the Carbon bits `RegisterEventHotKey` expects.
    private static let carbonBits: [(UInt64, UInt32)] = [
        (1 << 17, 1 << 9),  // Shift
        (1 << 18, 1 << 12), // Control
        (1 << 19, 1 << 11), // Option
        (1 << 20, 1 << 8),  // Command
    ]

    /// Keys with no printable character, named the way macOS menus show them.
    private static let keyNames: [CGKeyCode: String] = [
        36: "↩", 48: "⇥", 49: "Space", 51: "⌫", 53: "⎋", 117: "⌦",
        123: "←", 124: "→", 125: "↓", 126: "↑",
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6",
        98: "F7", 100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12",
    ]

    /// Human-readable label such as `⌘1` or `⇧⌘3`.
    var label: String {
        let symbols = Self.symbolOrder.filter { modifiers & $0.0 != 0 }.map(\.1).joined()
        let key = Self.keyNames[keyCode] ?? character.map { String($0).uppercased() } ?? "#\(keyCode)"
        return symbols + key
    }

    var carbonModifiers: UInt32 {
        Self.carbonBits.filter { modifiers & $0.0 != 0 }.reduce(0) { $0 | $1.1 }
    }

    /// Whether this works as a global shortcut: it needs ⌘, ⌃ or ⌥, or it would
    /// swallow ordinary typing.
    var hasCommandModifier: Bool {
        modifiers & ((1 << 18) | (1 << 19) | (1 << 20)) != 0
    }
}

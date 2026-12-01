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

    /// Human-readable label such as `⌘1` or `⇧⌘3`.
    var label: String {
        let symbols = Self.symbolOrder.filter { modifiers & $0.0 != 0 }.map(\.1).joined()
        return symbols + (character.map { String($0).uppercased() } ?? "#\(keyCode)")
    }
}

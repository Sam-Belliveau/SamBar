import CoreGraphics
import Foundation

/// Reads (and can repair) the "Switch to Desktop N" shortcuts from Mission Control.
///
/// Reading them — rather than assuming ⌘1…⌘9 — keeps the bar's labels and
/// clicks in step with whatever the user configured in System Settings.
enum MissionControlShortcuts {
    private static let domain = "com.apple.symbolichotkeys"
    private static let key = "AppleSymbolicHotKeys"
    /// Symbolic hotkey IDs 118…133 are "Switch to Desktop 1…16".
    private static let firstDesktopHotKeyID = 118
    static let supportedDesktopCount = 16

    /// Enabled shortcuts by desktop number.
    static func current() -> [Int: KeyCombo] {
        CFPreferencesAppSynchronize(domain as CFString)
        let stored = CFPreferencesCopyAppValue(key as CFString, domain as CFString)
        guard let table = stored as? [String: Any] else { return [:] }
        var combos: [Int: KeyCombo] = [:]
        for desktop in 1...supportedDesktopCount {
            let entry = table[String(firstDesktopHotKeyID + desktop - 1)] as? [String: Any]
            if let combo = entry.flatMap(parse) {
                combos[desktop] = combo
            }
        }
        return combos
    }

    private static func parse(_ entry: [String: Any]) -> KeyCombo? {
        guard
            entry["enabled"] as? Bool == true,
            let value = entry["value"] as? [String: Any],
            let parameters = value["parameters"] as? [Int], parameters.count == 3
        else { return nil }
        let noCharacter = 65_535
        let character = parameters[0] == noCharacter ? nil : UnicodeScalar(parameters[0]).map(Character.init)
        return KeyCombo(keyCode: CGKeyCode(parameters[1]), modifiers: UInt64(parameters[2]), character: character)
    }
}

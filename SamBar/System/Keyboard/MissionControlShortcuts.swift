import CoreGraphics
import Foundation
import OSLog

/// Reads and edits the "Switch to Desktop N" shortcuts from Mission Control.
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

    /// Saves shortcuts by desktop number (`nil` turns one off) and has the
    /// session pick them up without logging out. A shortcut moved to one desktop
    /// is taken off any other, as System Settings does.
    static func save(_ changes: [Int: KeyCombo?]) {
        var table = CFPreferencesCopyAppValue(key as CFString, domain as CFString) as? [String: Any] ?? [:]
        let reassigned = Set(changes.values.compactMap(\.self))
        for desktop in 1...supportedDesktopCount where changes[desktop] == nil {
            let id = hotKeyID(desktop)
            if let combo = (table[id] as? [String: Any]).flatMap(parse), reassigned.contains(combo) {
                table[id] = entry(for: nil, replacing: table[id])
            }
        }
        for (desktop, combo) in changes where (1...supportedDesktopCount).contains(desktop) {
            table[hotKeyID(desktop)] = entry(for: combo, replacing: table[hotKeyID(desktop)])
        }
        CFPreferencesSetAppValue(key as CFString, table as CFDictionary, domain as CFString)
        CFPreferencesAppSynchronize(domain as CFString)
        reloadSystemShortcuts()
    }

    private static func hotKeyID(_ desktop: Int) -> String {
        String(firstDesktopHotKeyID + desktop - 1)
    }

    static func entry(for combo: KeyCombo?, replacing old: Any?) -> [String: Any] {
        var entry = old as? [String: Any] ?? [:]
        entry["enabled"] = combo != nil
        if let combo {
            let noCharacter = 65_535
            let character = combo.character.flatMap(\.asciiValue).map(Int.init) ?? noCharacter
            let parameters = [character, Int(combo.keyCode), Int(combo.modifiers)]
            entry["value"] = ["type": "standard", "parameters": parameters]
        }
        return entry
    }

    /// Asks the running session to re-read shortcut preferences.
    private static func reloadSystemShortcuts() {
        let tool = "/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings"
        let process = Process()
        process.executableURL = URL(fileURLWithPath: tool)
        process.arguments = ["-u"]
        do {
            try process.run()
        } catch {
            Logger.system.error("Could not reload shortcuts: \(error)")
        }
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

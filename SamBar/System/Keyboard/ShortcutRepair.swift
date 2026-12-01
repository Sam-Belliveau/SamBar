import Foundation
import OSLog

/// Re-enables the default "Switch to Desktop N" shortcuts (⌘1…⌘0, then ⌘⇧1…⌘⇧6).
///
/// macOS occasionally drops these bindings; this replaces the old ⌘⇧K
/// `reset_desktops.sh` hotkey with a button in settings.
enum ShortcutRepair {
    private static let digitKeyCodes = [18, 19, 20, 21, 23, 22, 26, 28, 25, 29]
    private static let digitCharacters = Array("1234567890".unicodeScalars).map { Int($0.value) }
    private static let command = 1 << 20
    private static let shift = 1 << 17

    static func restoreDefaults() {
        let domain = "com.apple.symbolichotkeys" as CFString
        let key = "AppleSymbolicHotKeys" as CFString
        var table = CFPreferencesCopyAppValue(key, domain) as? [String: Any] ?? [:]
        for desktop in 1...MissionControlShortcuts.supportedDesktopCount {
            table[String(117 + desktop)] = entry(forDesktop: desktop)
        }
        CFPreferencesSetAppValue(key, table as CFDictionary, domain)
        CFPreferencesAppSynchronize(domain)
        reloadSystemShortcuts()
    }

    private static func entry(forDesktop desktop: Int) -> [String: Any] {
        let digit = (desktop - 1) % 10
        let modifiers = desktop <= 10 ? command : command | shift
        let parameters = [digitCharacters[digit], digitKeyCodes[digit], modifiers]
        return ["enabled": true, "value": ["type": "standard", "parameters": parameters]]
    }

    /// Asks the running session to re-read shortcut preferences without logging out.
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
}

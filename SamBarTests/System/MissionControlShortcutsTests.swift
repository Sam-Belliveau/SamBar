import Testing
@testable import SamBar

@Suite("Mission Control shortcuts")
struct MissionControlShortcutsTests {
    @Test("Defaults are ⌘1…⌘0, then ⇧⌘1…")
    func defaults() {
        #expect(ShortcutRepair.defaultShortcut(forDesktop: 1).label == "⌘1")
        #expect(ShortcutRepair.defaultShortcut(forDesktop: 10).label == "⌘0")
        #expect(ShortcutRepair.defaultShortcut(forDesktop: 11).label == "⇧⌘1")
    }

    @Test("Stored like System Settings: character, key code, modifiers")
    func storedEntry() {
        let entry = MissionControlShortcuts.entry(for: ShortcutRepair.defaultShortcut(forDesktop: 11), replacing: nil)
        let value = entry["value"] as? [String: Any]
        #expect(entry["enabled"] as? Bool == true)
        #expect(value?["type"] as? String == "standard")
        #expect(value?["parameters"] as? [Int] == [49, 18, 1_179_648])
    }

    @Test("Keys with no character store 65535")
    func noCharacter() {
        let combo = KeyCombo(keyCode: 122, modifiers: 1 << 18, character: nil)
        let value = MissionControlShortcuts.entry(for: combo, replacing: nil)["value"] as? [String: Any]
        #expect(value?["parameters"] as? [Int] == [65_535, 122, 1 << 18])
    }

    @Test("Turning one off keeps its old value")
    func turnOff() {
        let old: [String: Any] = ["enabled": true, "value": ["type": "standard", "parameters": [49, 18, 1 << 20]]]
        let entry = MissionControlShortcuts.entry(for: nil, replacing: old)
        #expect(entry["enabled"] as? Bool == false)
        #expect(entry["value"] != nil)
    }
}

import Testing
@testable import SamBar

@Suite("Key combos")
struct KeyComboTests {
    @Test("Command comes first, matching the original bar's ⌘⇧1 labels")
    func commandShift() {
        let combo = KeyCombo(keyCode: 18, modifiers: (1 << 20) | (1 << 17), character: "1")
        #expect(combo.label == "⌘⇧1")
    }

    @Test func allModifiers() {
        let combo = KeyCombo(keyCode: 0, modifiers: (1 << 20) | (1 << 18) | (1 << 19) | (1 << 17), character: "a")
        #expect(combo.label == "⌘⌃⌥⇧A")
    }

    @Test func noCharacterShowsKeyCode() {
        #expect(KeyCombo(keyCode: 122, modifiers: 0, character: nil).label == "#122")
    }
}

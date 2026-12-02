import Testing
@testable import SamBar

@Suite("Key combos")
struct KeyComboTests {
    @Test("Modifiers follow Apple's order: Control, Option, Shift, Command")
    func shiftCommand() {
        let combo = KeyCombo(keyCode: 18, modifiers: (1 << 20) | (1 << 17), character: "1")
        #expect(combo.label == "⇧⌘1")
    }

    @Test func allModifiers() {
        let combo = KeyCombo(keyCode: 0, modifiers: (1 << 20) | (1 << 18) | (1 << 19) | (1 << 17), character: "a")
        #expect(combo.label == "⌃⌥⇧⌘A")
    }

    @Test func unknownKeyShowsKeyCode() {
        #expect(KeyCombo(keyCode: 200, modifiers: 0, character: nil).label == "#200")
    }

    @Test func specialKeysAreNamed() {
        #expect(KeyCombo(keyCode: 122, modifiers: 1 << 20, character: nil).label == "⌘F1")
        #expect(KeyCombo(keyCode: 49, modifiers: 1 << 18, character: " ").label == "⌃Space")
    }

    @Test("⇧⌘ maps to Carbon's shiftKey | cmdKey")
    func carbonModifiers() {
        let combo = KeyCombo(keyCode: 40, modifiers: (1 << 20) | (1 << 17), character: "k")
        #expect(combo.carbonModifiers == (1 << 8) | (1 << 9))
        #expect(KeyCombo(keyCode: 40, modifiers: (1 << 18) | (1 << 19), character: "k").carbonModifiers == 0x1800)
    }

    @Test func shiftAloneIsNotAShortcut() {
        #expect(!KeyCombo(keyCode: 40, modifiers: 1 << 17, character: "k").hasCommandModifier)
        #expect(KeyCombo(keyCode: 40, modifiers: 1 << 19, character: "k").hasCommandModifier)
    }
}

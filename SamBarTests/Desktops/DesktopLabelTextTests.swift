import Testing
@testable import SamBar

@Suite("Desktop labels")
struct DesktopLabelTextTests {
    private let commandOne = KeyCombo(keyCode: 18, modifiers: 1 << 20, character: "1")

    @Test func shortcut() {
        #expect(DesktopLabelText.make(number: 1, shortcut: commandOne, name: "Web", style: .shortcut) == "⌘1")
    }

    @Test func shortcutFallsBackToNumber() {
        #expect(DesktopLabelText.make(number: 17, shortcut: nil, name: "", style: .shortcut) == "17")
    }

    @Test func nameFallsBackToNumber() {
        #expect(DesktopLabelText.make(number: 4, shortcut: nil, name: "", style: .name) == "4")
        #expect(DesktopLabelText.make(number: 4, shortcut: nil, name: "Mail", style: .name) == "Mail")
    }

    @Test func shortcutAndName() {
        let label = DesktopLabelText.make(number: 1, shortcut: commandOne, name: "Web", style: .shortcutAndName)
        #expect(label == "⌘1 Web")
    }
}

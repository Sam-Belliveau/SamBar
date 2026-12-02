import AppKit
import Testing
@testable import SamBar

@Suite("Modifier keys")
struct ModifierKeysTests {
    @Test("Shift alone marks a window for closing, Caps Lock or not")
    func shiftAlone() {
        #expect(ModifierKeys.isShiftOnly(.shift))
        #expect(ModifierKeys.isShiftOnly([.shift, .capsLock]))
    }

    @Test("Shift with another modifier, or no Shift, doesn't")
    func otherModifiers() {
        #expect(!ModifierKeys.isShiftOnly([]))
        #expect(!ModifierKeys.isShiftOnly([.shift, .command]))
        #expect(!ModifierKeys.isShiftOnly([.shift, .option]))
        #expect(!ModifierKeys.isShiftOnly(.control))
    }
}

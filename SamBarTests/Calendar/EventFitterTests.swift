import CoreGraphics
import Testing
@testable import SamBar

@Suite("Fitting events beside the desktops")
struct EventFitterTests {
    private func fit(_ widths: [CGFloat], in available: CGFloat) -> Int {
        EventFitter.visibleCount(itemWidths: widths, available: available, spacing: 10, overflowWidth: { _ in 30 })
    }

    @Test("Everything fits")
    func allFit() {
        #expect(fit([100, 100], in: 210) == 2)
    }

    @Test("Leaves room for the +N pill when something is cut")
    func reservesOverflow() {
        // 100 + 10 + 100 = 210 fits alone, but a third item needs the +N pill: 210 + 10 + 30 > 240.
        #expect(fit([100, 100, 100], in: 240) == 1)
    }

    @Test("Always shows the soonest event, even if it doesn't fit")
    func atLeastOne() {
        #expect(fit([500], in: 100) == 1)
    }

    @Test func nothingToShow() {
        #expect(fit([], in: 100) == 0)
    }
}

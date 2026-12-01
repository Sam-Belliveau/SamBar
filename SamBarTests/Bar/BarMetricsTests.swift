import CoreGraphics
import Testing
@testable import SamBar

@Suite("Bar geometry")
struct BarMetricsTests {
    @Test("Square corners and deep padding need no extra clearance")
    func noClearance() {
        #expect(BarMetrics.cornerClearance(radius: 0, verticalInset: 3) == 0)
        #expect(BarMetrics.cornerClearance(radius: 4, verticalInset: 6) == 0)
    }

    @Test("Content touching the top of a capsule clears the whole radius")
    func fullClearance() {
        #expect(BarMetrics.cornerClearance(radius: 12, verticalInset: 0) == 12)
    }

    @Test("Content corners land exactly on the arc")
    func onArc() {
        let radius: CGFloat = 11.5
        let inset: CGFloat = 3
        let x = BarMetrics.cornerClearance(radius: radius, verticalInset: inset)
        let distance = ((radius - x) * (radius - x) + (radius - inset) * (radius - inset)).squareRoot()
        #expect(abs(distance - radius) < 0.0001)
    }

    @Test("Notch pills use half the padding above and none below; floating pills pad both and lift")
    func heights() {
        let notch = metrics(isNotch: true)
        let floating = metrics(isNotch: false)
        #expect(notch.topPadding == 1.5)
        #expect(notch.pillHeight == 18.5)
        #expect(notch.windowHeight == 18.5)
        #expect(floating.pillHeight == 23)
        #expect(floating.windowHeight == 29)
    }

    private func metrics(isNotch: Bool) -> BarMetrics {
        BarMetrics(isNotch: isNotch, contentHeight: 17, padding: 3, spacing: 6, cornerRadius: 8, iconSize: 17)
    }
}

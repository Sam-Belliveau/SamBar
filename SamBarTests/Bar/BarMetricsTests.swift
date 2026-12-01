import CoreGraphics
import Testing
@testable import SamBar

@Suite("Bar geometry")
struct BarMetricsTests {
    @Test("Notch pills pad above but not below; floating pills pad both and lift by the spacing")
    func heights() {
        let notch = metrics(isNotch: true)
        let floating = metrics(isNotch: false)
        #expect(notch.topPadding == 3)
        #expect(notch.pillHeight == 20)
        #expect(notch.windowHeight == 20)
        #expect(floating.pillHeight == 23)
        #expect(floating.windowHeight == 29)
    }

    private func metrics(isNotch: Bool) -> BarMetrics {
        BarMetrics(
            isNotch: isNotch,
            contentHeight: 17,
            horizontalPadding: 6,
            verticalPadding: 3,
            spacing: 6,
            cornerRadius: 8,
            iconSize: 17,
            iconInset: 0,
            visibleHeight: 17
        )
    }
}

import CoreGraphics
import Testing
@testable import SamBar

@Suite("Bar geometry")
struct BarMetricsTests {
    @Test("Pills pad above and below separately; floating pills also lift by the spacing")
    func heights() {
        let notch = metrics(isNotch: true)
        let floating = metrics(isNotch: false)
        #expect(notch.topPadding == 3)
        #expect(notch.bottomPadding == 2)
        #expect(notch.pillHeight == 22)
        #expect(notch.windowHeight == 22)
        #expect(floating.pillHeight == 22)
        #expect(floating.windowHeight == 28)
    }

    private func metrics(isNotch: Bool) -> BarMetrics {
        BarMetrics(
            isNotch: isNotch,
            contentHeight: 17,
            horizontalPadding: 6,
            verticalPadding: 3,
            bottomPadding: 2,
            spacing: 6,
            cornerRadius: 8,
            iconSize: 17,
            iconInset: 0,
            visibleHeight: 17
        )
    }
}

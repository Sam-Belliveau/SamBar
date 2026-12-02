import CoreGraphics
import Testing
@testable import SamBar

@Suite("Bar geometry")
struct BarMetricsTests {
    @Test("Notch pills pad above and a hairline below; floating pills pad both and lift by the bottom gap")
    func heights() {
        let notch = metrics(isNotch: true)
        let floating = metrics(isNotch: false)
        #expect(notch.topPadding == 3)
        #expect(notch.bottomPadding == 1)
        #expect(notch.pillHeight == 21)
        #expect(notch.windowHeight == 21)
        #expect(floating.bottomPadding == floating.topPadding)
        #expect(floating.pillHeight == 23)
        #expect(floating.windowHeight == 27)
    }

    @Test("Hover headroom sits above the pills and never changes the window height windows avoid")
    func hoverHeadroom() {
        var notch = metrics(isNotch: true)
        notch.hoverGrowth = 0.05
        #expect(notch.windowHeight == 21)
        #expect(notch.hoverHeadroom == 2)
        #expect(notch.panelHeight == 23)
        #expect(metrics(isNotch: true).hoverHeadroom == 0)
    }

    private func metrics(isNotch: Bool) -> BarMetrics {
        BarMetrics(
            isNotch: isNotch,
            contentHeight: 17,
            horizontalPadding: 6,
            verticalPadding: 3,
            spacing: 6,
            bottomGap: 4,
            cornerRadius: 8,
            iconSize: 17,
            iconInset: 0,
            visibleHeight: 17
        )
    }
}

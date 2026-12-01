import CoreGraphics
import Testing
@testable import SamBar

@Suite("Event pill widths")
struct EventPillMetricsTests {
    private let titleFont = FontSpec(family: "", size: 14, weight: .regular)
    private let timeFont = FontSpec(family: "", size: 14, weight: .bold)

    /// `visible` 0 means no text inset; larger values pad text out toward it.
    private func metrics(maxTitle: CGFloat = 400, stacked: Bool = true, visible: CGFloat = 0) -> EventPillMetrics {
        EventPillMetrics(
            titleFont: titleFont,
            maxTitleWidth: maxTitle,
            timeFont: timeFont,
            sidePadding: 6,
            stacksTime: stacked,
            visibleHeight: visible
        )
    }

    @Test("Short titles shrink to their text")
    func shrinks() {
        #expect(metrics().titleWidth("Gym") == TextMeasurer.width(of: "Gym", font: titleFont))
    }

    @Test("Long titles stop at the maximum (and scroll)")
    func caps() {
        #expect(metrics(maxTitle: 50).titleWidth("A rather long meeting title") == 50)
    }

    @Test("A stacked time pill adds its own side padding")
    func stackedPadding() {
        let difference = metrics(stacked: true).eventWidth(title: "Gym", time: "1:25 PM")
            - metrics(stacked: false).eventWidth(title: "Gym", time: "1:25 PM")
        #expect(difference == 6)
    }

    @Test("Each text pads out to the visible height on both sides, by its own capitals")
    func textInset() {
        let visible: CGFloat = 30
        let expected = (visible - titleFont.capHeight) + (visible - timeFont.capHeight)
        let difference = metrics(visible: visible).eventWidth(title: "Gym", time: "1:25 PM")
            - metrics(visible: 0).eventWidth(title: "Gym", time: "1:25 PM")
        #expect(abs(difference - expected) < 0.001)
    }
}

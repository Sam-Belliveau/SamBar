import CoreGraphics

/// Decides how many event pills fit beside the desktops, replacing SketchyBar's
/// "characters × 8px" estimate with real measured widths.
enum EventFitter {
    /// The number of leading items that fit in `available`, keeping room for a
    /// "+N" pill whenever items are left out. Shows at least one item if there are any.
    static func visibleCount(
        itemWidths: [CGFloat],
        available: CGFloat,
        spacing: CGFloat,
        overflowWidth: (Int) -> CGFloat
    ) -> Int {
        var used: CGFloat = 0
        var count = 0
        for (index, width) in itemWidths.enumerated() {
            let next = used + (index == 0 ? 0 : spacing) + width
            let leftOut = itemWidths.count - index - 1
            let reserve = leftOut > 0 ? spacing + overflowWidth(leftOut) : 0
            guard next + reserve <= available else { break }
            used = next
            count = index + 1
        }
        return max(count, min(itemWidths.count, 1))
    }
}

/// Widths of the calendar's pills, mirroring `EventPill`'s layout, measured with
/// the exact fonts they are drawn in.
struct EventPillMetrics {
    let titleFont: FontSpec
    let maxTitleWidth: CGFloat
    let timeFont: FontSpec
    /// `BarMetrics.padding`: the pill's side padding and the title–time gap.
    let sidePadding: CGFloat
    /// The time sits in an inner pill with side padding of its own.
    let stacksTime: Bool
    /// Text pads out to this height, like an icon; see `BarMetrics.textInset(for:)`.
    let visibleHeight: CGFloat

    func titleWidth(_ title: String) -> CGFloat {
        min(TextMeasurer.width(of: title, font: titleFont), maxTitleWidth)
    }

    func eventWidth(title: String, time: String) -> CGFloat {
        let timeText = TextMeasurer.width(of: time, font: timeFont) + inset(timeFont) * 2
        let timePart = stacksTime ? timeText + sidePadding * 2 : timeText + sidePadding
        return sidePadding + titleWidth(title) + inset(titleFont) * 2 + sidePadding + timePart
    }

    func countWidth(_ hidden: Int) -> CGFloat {
        sidePadding * 2 + inset(timeFont) * 2 + TextMeasurer.width(of: "+\(hidden)", font: timeFont)
    }

    private func inset(_ font: FontSpec) -> CGFloat {
        max(0, (visibleHeight - font.capHeight) / 2)
    }
}

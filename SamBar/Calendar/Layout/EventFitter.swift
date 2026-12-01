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

/// Widths of the calendar's pills, measured with the exact fonts they are drawn in.
struct EventPillMetrics {
    let titleFont: FontSpec
    let timeFont: FontSpec
    let maxTitleWidth: CGFloat
    let padding: CGFloat
    let gap: CGFloat
    /// The time sits in an inner pill, which adds its own padding on both sides.
    let stacksTime: Bool

    func titleWidth(_ title: String) -> CGFloat {
        min(TextMeasurer.width(of: title, font: titleFont), maxTitleWidth)
    }

    func eventWidth(title: String, time: String) -> CGFloat {
        let titlePart = title.isEmpty ? 0 : titleWidth(title) + gap
        let innerPadding = stacksTime && !title.isEmpty ? padding : 0
        return padding * 2 + innerPadding + titlePart + TextMeasurer.width(of: time, font: timeFont)
    }

    func countWidth(_ hidden: Int) -> CGFloat {
        padding * 2 + TextMeasurer.width(of: "+\(hidden)", font: timeFont)
    }
}

import SwiftUI

/// Whether text is a label (desktop names, times) or supporting (event titles).
enum BarTextRole {
    case primary
    case secondary
}

/// Font, color and vertical position for text in the bar.
///
/// With automatic color the text uses the hierarchical `.primary`/`.secondary`
/// styles, which Liquid Glass adapts to stay legible over light or dark content.
/// Text is shifted by its measured optical offset so the capitals, not the line
/// box, centre against the icons beside them, and inset at its sides by the
/// space it leaves above and below (`BarMetrics.textInset`) so it looks evenly
/// padded on every edge.
struct BarText: ViewModifier {
    let role: BarTextRole
    let font: FontSpec

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics

    func body(content: Content) -> some View {
        content
            .font(font.font)
            .foregroundStyle(color)
            .offset(y: -font.opticalCenterOffset)
            .padding(.horizontal, metrics.textInset)
    }

    private var color: AnyShapeStyle {
        switch (style.usesAutomaticTextColor, role) {
        case (true, .primary): AnyShapeStyle(.primary)
        case (true, .secondary): AnyShapeStyle(.secondary)
        case (false, .primary): AnyShapeStyle(HexColor.color(style.primaryTextHex))
        case (false, .secondary): AnyShapeStyle(HexColor.color(style.secondaryTextHex))
        }
    }
}

extension View {
    func barText(_ role: BarTextRole, font: FontSpec) -> some View {
        modifier(BarText(role: role, font: font))
    }
}

import SwiftUI

/// Whether text is a label (desktop names, times) or supporting (event titles).
enum BarTextRole {
    case primary
    /// Event titles: primary when colors are automatic (for legibility), or the
    /// custom event title color.
    case title
}

/// Font, color and vertical position for text in the bar.
///
/// With automatic color the text uses the hierarchical `.primary`/`.secondary`
/// styles, which Liquid Glass adapts to stay legible over light or dark content.
/// Text is shifted by its measured optical offset so the capitals, not the line
/// box, centre against the icons beside them, and inset at its sides by the
/// space it leaves above and below (`BarMetrics.textInset(for:)`) so it looks evenly
/// padded on every edge.
struct BarText: ViewModifier {
    let role: BarTextRole
    let font: FontSpec

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        content
            .font(font.font)
            .foregroundStyle(color)
            .offset(y: -font.opticalCenterOffset)
            .padding(.horizontal, metrics.textInset(for: font))
    }

    private var color: AnyShapeStyle {
        // Increase Contrast always gets the system's primary label color.
        switch (style.usesAutomaticTextColor || contrast == .increased, role) {
        case (true, _): AnyShapeStyle(.primary)
        case (false, .primary): AnyShapeStyle(HexColor.color(style.primaryTextHex))
        case (false, .title): AnyShapeStyle(HexColor.color(style.secondaryTextHex))
        }
    }
}

extension View {
    func barText(_ role: BarTextRole, font: FontSpec) -> some View {
        modifier(BarText(role: role, font: font))
    }
}

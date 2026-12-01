import SwiftUI

/// Which sides of a pill get the standard inner padding. The side holding a
/// stacked inner pill is left flush, so the inner pill shares the outer edge.
struct PillEdges: OptionSet, Sendable {
    let rawValue: Int

    static let leading = Self(rawValue: 1 << 0)
    static let trailing = Self(rawValue: 1 << 1)
    static let both: Self = [.leading, .trailing]
}

/// Draws content as a pill: padding, height, material and border, all from
/// `StyleSettings`. Every island in the bar goes through this one modifier.
struct PillSurface: ViewModifier {
    /// Active desktop, or an event that is happening soon.
    let isHighlighted: Bool
    let paddedEdges: PillEdges

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics

    func body(content: Content) -> some View {
        let shape = PillShape(placement: style.placement, cornerRadius: metrics.cornerRadius)
        content
            .padding(.leading, paddedEdges.contains(.leading) ? style.pillPadding : 0)
            .padding(.trailing, paddedEdges.contains(.trailing) ? style.pillPadding : 0)
            .modifier(PillContentPlacement())
            // Icons animating out while the pill shrinks must not spill past its edge.
            .clipShape(shape)
            // The border is part of the content so it draws above the glass, not under it.
            .overlay { PillBorder(shape: shape, isHighlighted: isHighlighted) }
            .modifier(PillMaterialFill(shape: shape, material: style.material, tint: tint))
            .contentShape(shape)
    }

    private var tint: Color {
        HexColor.color(isHighlighted ? style.activeTintHex : style.tintHex)
    }
}

/// A pill stacked inside another one — the `⌘N` label of a desktop, or an
/// event's time. It gets a solid darker fill rather than a second layer of
/// glass, which would blur the glass beneath it.
struct InnerPillSurface: ViewModifier {
    let isHighlighted: Bool

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics

    func body(content: Content) -> some View {
        let shape = PillShape(placement: style.placement, cornerRadius: metrics.cornerRadius)
        content
            .padding(.horizontal, style.pillPadding)
            .modifier(PillContentPlacement())
            .background(HexColor.color(style.innerTintHex), in: shape)
            .overlay { PillBorder(shape: shape, isHighlighted: isHighlighted) }
    }
}

/// Places content inside a pill: centred in a band as tall as the tallest
/// content (so text lines up with the icons' centres), with `BarMetrics`'
/// padding above and below. In notch placement the bottom padding is a small
/// inset, so content sits on the bezel instead of being balanced against it.
private struct PillContentPlacement: ViewModifier {
    @Environment(\.barMetrics) private var metrics

    func body(content: Content) -> some View {
        content
            .frame(height: metrics.contentHeight)
            .padding(.top, metrics.topPadding)
            .padding(.bottom, metrics.bottomPadding)
    }
}

/// The outline shared by outer and inner pills; brighter when highlighted.
///
/// A notch pill grows out of the screen edge, so its outline runs up the sides
/// and over the top only: the bottom stroke is masked away.
private struct PillBorder: View {
    let shape: PillShape
    let isHighlighted: Bool

    @Environment(StyleSettings.self) private var style

    var body: some View {
        let width = style.borderWidth
        shape
            .strokeBorder(HexColor.color(isHighlighted ? style.activeBorderHex : style.borderHex), lineWidth: width)
            .mask {
                VStack(spacing: 0) {
                    Rectangle()
                    Color.clear.frame(height: style.placement == .notch ? width : 0)
                }
            }
    }
}

/// The surface under a pill's content.
private struct PillMaterialFill: ViewModifier {
    let shape: PillShape
    let material: PillMaterial
    let tint: Color

    func body(content: Content) -> some View {
        switch material {
        case .glass:
            content.glassEffect(.regular.tint(tint).interactive(), in: shape)
        case .clearGlass:
            content.glassEffect(.clear.tint(tint).interactive(), in: shape)
        case .frosted:
            content
                .background(tint, in: shape)
                .background(.ultraThinMaterial, in: shape)
        case .solid:
            content.background(tint, in: shape)
        }
    }
}

extension View {
    func pill(highlighted: Bool = false, padded edges: PillEdges = .both) -> some View {
        modifier(PillSurface(isHighlighted: highlighted, paddedEdges: edges))
    }

    func innerPill(highlighted: Bool = false) -> some View {
        modifier(InnerPillSurface(isHighlighted: highlighted))
    }
}

import SwiftUI

/// Which sides of a pill get side padding. The side holding a stacked inner
/// pill is left flush, so the inner pill shares the outer pill's edge.
struct PillEdges: OptionSet, Sendable {
    let rawValue: Int

    static let leading = Self(rawValue: 1 << 0)
    static let trailing = Self(rawValue: 1 << 1)
    static let both: Self = [.leading, .trailing]
}

/// Draws content as a pill: side padding and height from `BarMetrics`, material
/// and outline from `StyleSettings`. Every island in the bar goes through here.
///
/// Children of a pill are full pill height: inner pills fill it, and everything
/// else is wrapped in `pillBand()`, which places it in the content band. That
/// way an inner pill is never squeezed into the band and pushed off the edge.
struct PillSurface: ViewModifier {
    /// Active desktop, or an event that is happening soon.
    let isHighlighted: Bool
    let paddedEdges: PillEdges

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Environment(\.pillStyleOverride) private var override

    func body(content: Content) -> some View {
        let placement = override.placement ?? style.placement
        let shape = PillShape(placement: placement, cornerRadius: metrics.cornerRadius)
        content
            .padding(.leading, paddedEdges.contains(.leading) ? metrics.horizontalPadding : 0)
            .padding(.trailing, paddedEdges.contains(.trailing) ? metrics.horizontalPadding : 0)
            .frame(height: metrics.pillHeight)
            // Anything animating in or out stays inside the pill.
            .clipShape(shape)
            // Drawn with the content so the outline sits above the glass, not under it.
            .overlay { PillOutline(shape: shape, isHighlighted: isHighlighted) }
            .modifier(PillMaterialFill(
                material: override.material ?? style.material,
                tint: HexColor.color(style.tintHex),
                tintOpacity: HexColor.nsColor(style.tintHex).alphaComponent,
                shape: shape,
                cornerRadius: metrics.cornerRadius,
                isNotch: placement == .notch
            ))
            .contentShape(shape)
    }
}

/// A pill stacked inside another one — a desktop's label or an event's time.
/// It gets a light fill instead of a second layer of glass, which would blur
/// the glass beneath it.
struct InnerPillSurface: ViewModifier {
    let isHighlighted: Bool

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Environment(\.pillStyleOverride) private var override

    func body(content: Content) -> some View {
        let shape = PillShape(placement: override.placement ?? style.placement, cornerRadius: metrics.cornerRadius)
        content
            .padding(.horizontal, metrics.horizontalPadding)
            .pillBand()
            .background(HexColor.color(style.innerTintHex), in: shape)
            .overlay { PillOutline(shape: shape, isHighlighted: isHighlighted) }
    }
}

/// Centres content in a band as tall as the tallest content, so text lines up
/// with icons, then adds the padding above (and below, when floating). In notch
/// placement content sits directly on the bezel. The result is pill height.
private struct PillBand: ViewModifier {
    @Environment(\.barMetrics) private var metrics

    func body(content: Content) -> some View {
        content
            .frame(height: metrics.contentHeight)
            .padding(.top, metrics.topPadding)
            .padding(.bottom, metrics.bottomPadding)
    }
}

/// The outline: brighter when highlighted. A notch pill grows out of the screen
/// edge, so its outline runs up the sides and over the top only.
private struct PillOutline: View {
    let shape: PillShape
    let isHighlighted: Bool

    @Environment(StyleSettings.self) private var style
    @Environment(\.pillStyleOverride) private var override

    var body: some View {
        let width = style.borderWidth
        let isNotch = (override.placement ?? style.placement) == .notch
        shape
            .strokeBorder(HexColor.color(isHighlighted ? style.activeBorderHex : style.borderHex), lineWidth: width)
            .mask {
                VStack(spacing: 0) {
                    Rectangle()
                    Color.clear.frame(height: isNotch ? width : 0)
                }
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

    /// Places non-pill content (text, icons) in the pill's content band.
    func pillBand() -> some View {
        modifier(PillBand())
    }
}

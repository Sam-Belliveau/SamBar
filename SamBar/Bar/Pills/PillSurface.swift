import AppKit
import SwiftUI

/// Which sides of a pill get side padding. The side holding a stacked inner
/// pill is left flush, so the inner pill shares the outer pill's edge.
struct PillEdges: OptionSet, Sendable {
    let rawValue: Int

    static let leading = Self(rawValue: 1 << 0)
    static let trailing = Self(rawValue: 1 << 1)
    static let both: Self = [.leading, .trailing]
}

/// Draws content as a pill: side padding and height from `BarMetrics`, clear
/// the chosen glass from `PillGlass`. Every island in the bar goes through here.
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
    @Environment(\.colorSchemeContrast) private var contrast
    @GestureState private var isPressed = false

    func body(content: Content) -> some View {
        let placement = override.placement ?? style.placement
        let shape = PillShape(placement: placement, cornerRadius: metrics.cornerRadius)
        content
            .padding(.leading, paddedEdges.contains(.leading) ? metrics.horizontalPadding : 0)
            .padding(.trailing, paddedEdges.contains(.trailing) ? metrics.horizontalPadding : 0)
            .frame(height: metrics.pillHeight)
            // Anything animating in or out stays inside the pill.
            .clipShape(shape)
            .modifier(PillGlass(
                kind: (override.material ?? style.material).glassKind,
                shape: shape,
                cornerRadius: metrics.cornerRadius,
                isNotch: placement == .notch,
                samplesWindowContent: override.samplesWindowContent,
                options: style.glassOptions(refraction: override.refraction)
            ))
            // Outlines the pill and its headers together.
            .overlayPreferenceValue(HeaderPillBoundsKey.self) { anchors in
                GeometryReader { proxy in
                    PillSheen(
                        shape: shape,
                        isNotch: placement == .notch,
                        strength: sheenStrength,
                        headers: anchors.map { proxy[$0] }
                    )
                }
            }
            // A pressed pill dims slightly: custom buttons need a press state.
            .brightness(isPressed ? -0.08 : 0)
            .simultaneousGesture(
                DragGesture(minimumDistance: 0).updating($isPressed) { _, pressed, _ in pressed = true }
            )
            .contentShape(shape)
    }

    /// Increase Contrast brightens every edge, and keeps inactive ones visible
    /// so each pill's bounds stay clear.
    private var sheenStrength: Double {
        let increased = contrast == .increased
        let inactive = increased ? max(style.inactiveEdge, 0.5) : style.inactiveEdge
        return style.edgeHighlight * (isHighlighted ? 1 : inactive) * (increased ? 1.5 : 1)
    }
}

/// A pill stacked inside another one — a desktop's label or an event's time.
/// It is always darker than the body: clear glass, dimmed, so it reads as a
/// recessed tab whatever the body is made of, and its white label gets the
/// most contrast.
struct InnerPillSurface: ViewModifier {
    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Environment(\.pillStyleOverride) private var override

    func body(content: Content) -> some View {
        let placement = override.placement ?? style.placement
        let shape = PillShape(placement: placement, cornerRadius: metrics.cornerRadius)
        content
            .padding(.horizontal, metrics.horizontalPadding)
            .pillBand()
            .modifier(PillGlass(
                kind: .clear,
                shape: shape,
                cornerRadius: metrics.cornerRadius,
                isNotch: placement == .notch,
                samplesWindowContent: override.samplesWindowContent,
                options: style.glassOptions(refraction: override.refraction)
            ))
            .anchorPreference(key: HeaderPillBoundsKey.self, value: .bounds) { [$0] }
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

extension View {
    func pill(highlighted: Bool = false, padded edges: PillEdges = .both) -> some View {
        modifier(PillSurface(isHighlighted: highlighted, paddedEdges: edges))
    }

    func innerPill() -> some View {
        modifier(InnerPillSurface())
    }

    /// Places non-pill content (text, icons) in the pill's content band.
    func pillBand() -> some View {
        modifier(PillBand())
    }
}

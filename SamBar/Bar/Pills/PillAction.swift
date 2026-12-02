import SwiftUI

/// Makes a whole pill a button: it grows a little while the pointer is over it,
/// dims while pressed, and runs `action` when the click is released inside it.
///
/// Press and tap are one gesture on one view. A separate press gesture inside
/// the pill would win over a tap gesture outside it, so the pill would animate
/// but never act. The action gets the click's location in the pill's own
/// coordinates, so a pill can route it to the nearest of its parts.
///
/// Growth never moves anything: it is a scale effect from the bottom edge,
/// capped so a pill stops short of its neighbours and the screen edge, and the
/// bar window keeps headroom above the pills for it (`BarMetrics.hoverHeadroom`).
private struct PillAction: ViewModifier {
    let action: @MainActor (CGPoint) -> Void

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.pillIsTargeted) private var isTargeted
    @GestureState private var isPressed = false
    @State private var isHovered = false
    @State private var size = CGSize.zero

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($isPressed) { _, pressed, _ in pressed = true }
                    .onEnded { value in
                        if CGRect(origin: .zero, size: size).contains(value.location) { action(value.location) }
                    }
            )
            .brightness(brightness)
            .scaleEffect(scale, anchor: .bottom)
            .animation(BarTransitions.hoverSpring, value: isHovered || isTargeted)
            .onHover { isHovered = $0 }
    }

    /// With Reduce Motion on, hovering brightens instead of growing.
    private var brightness: Double {
        if isPressed { return -0.08 }
        return (isHovered || isTargeted) && reduceMotion ? 0.06 : 0
    }

    private var scale: CGFloat {
        guard isHovered || isTargeted, !reduceMotion, size.width > 0 else { return 1 }
        // Each side may use three quarters of the spacing, so a gap always remains.
        let roomPerSide = metrics.spacing * 0.75
        return 1 + min(metrics.hoverGrowth, 2 * roomPerSide / size.width)
    }
}

extension EnvironmentValues {
    /// Draws a pill as hovered although the pointer isn't over it, for a drag
    /// passing over it (see `DragSwitcher`).
    @Entry var pillIsTargeted = false
}

extension View {
    func pillAction(_ action: @escaping @MainActor () -> Void) -> some View {
        modifier(PillAction { _ in action() })
    }

    /// A pill action that is told where in the pill the click landed.
    func pillAction(at action: @escaping @MainActor (CGPoint) -> Void) -> some View {
        modifier(PillAction(action: action))
    }
}

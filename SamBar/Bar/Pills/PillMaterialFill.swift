import SwiftUI

/// The surface under a pill, always a system material: Apple's Liquid Glass
/// (regular or clear), the classic ultra-thin or thin blur, a Dock-style
/// vibrant blur that stays active, or a solid color.
/// Shared with the settings previews, so what you pick is what you get.
///
/// The glass is left untouched unless a tint with some opacity is chosen: even a
/// fully clear tint switches Liquid Glass to its tinted variant.
struct PillMaterialFill<FillShape: Shape>: ViewModifier {
    let material: PillMaterial
    let tint: Color
    let tintOpacity: Double
    let shape: FillShape
    let cornerRadius: CGFloat
    let isNotch: Bool

    @Environment(\.pillStyleOverride) private var override

    func body(content: Content) -> some View {
        switch material {
        case .glass:
            content.glassEffect(tinted(.regular), in: shape)
        case .clearGlass:
            content.glassEffect(tinted(.clear), in: shape)
        case .ultraThin:
            content.background(tintLayer, in: shape).background(.ultraThinMaterial, in: shape)
        case .thin:
            content.background(tintLayer, in: shape).background(.thinMaterial, in: shape)
        case .vibrant:
            content
                .background(tintLayer, in: shape)
                .background {
                    VibrantBackground(
                        cornerRadius: cornerRadius,
                        isNotch: isNotch,
                        blursWithinWindow: override.blursWithinWindow
                    )
                }
        case .solid:
            content.background(tint.opacity(1), in: shape)
        }
    }

    private var hasTint: Bool { tintOpacity > 0.001 }

    private func tinted(_ glass: Glass) -> Glass {
        hasTint ? glass.tint(tint) : glass
    }

    private var tintLayer: Color {
        hasTint ? tint : .clear
    }
}

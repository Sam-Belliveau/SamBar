import SwiftUI

/// The surface under a pill: Apple's Liquid Glass, or a blur or solid color.
/// Shared with the settings previews, so what you pick is what you get.
struct PillMaterialFill<FillShape: Shape>: ViewModifier {
    let material: PillMaterial
    let tint: Color
    let shape: FillShape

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
            content.background(tint.opacity(1), in: shape)
        }
    }
}

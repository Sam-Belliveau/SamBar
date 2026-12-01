import SwiftUI

/// What SamBar Glass needs to know about a pill's outline.
struct GlassGeometry: Sendable {
    let cornerRadius: CGFloat
    let isNotch: Bool
}

/// The surface under a pill: SamBar's shader glass, Apple's Liquid Glass, or a
/// blur or solid color. Shared with the settings previews, so what you pick is
/// what you get.
struct PillMaterialFill<FillShape: Shape>: ViewModifier {
    let material: PillMaterial
    let tint: Color
    let shape: FillShape
    let geometry: GlassGeometry

    @Environment(\.backdropFeed) private var feed

    func body(content: Content) -> some View {
        switch material {
        case .samBarGlass:
            if let feed, let image = feed.image {
                content.background {
                    SamBarGlassSurface(
                        feed: feed,
                        image: image,
                        cornerRadius: geometry.cornerRadius,
                        isNotch: geometry.isNotch
                    )
                }
            } else {
                // No capture yet (or no permission): Apple's glass stands in.
                content.glassEffect(.regular.tint(tint).interactive(), in: shape)
            }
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

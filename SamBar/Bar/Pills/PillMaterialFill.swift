import AppKit
import SwiftUI

/// The surface under a pill: Apple's Liquid Glass (regular or clear) or a solid
/// color. Shared with the settings previews, so what you pick is what you get.
///
/// `dimming` darkens or colors the pill the way Apple recommends: as a layer
/// *beneath* the glass, which the glass then refracts. (Glass's own `tint` is an
/// emphasis color that the glass lightens, so it can't darken.) Clear glass
/// without one gets Apple's suggested 35% black, since it is meant for busy
/// backgrounds where text would otherwise be hard to read.
struct PillMaterialFill<FillShape: Shape>: ViewModifier {
    let material: PillMaterial
    let dimmingHex: String
    let shape: FillShape

    func body(content: Content) -> some View {
        switch material {
        case .glass:
            content
                .glassEffect(.regular.interactive(), in: shape)
                .background(dimming, in: shape)
        case .clearGlass:
            content
                .glassEffect(.clear.interactive(), in: shape)
                .background(hasDimming ? dimming : Color.black.opacity(0.35), in: shape)
        case .solid:
            content.background(solidColor, in: shape)
        }
    }

    private var dimming: Color { HexColor.color(dimmingHex) }
    private var hasDimming: Bool { HexColor.nsColor(dimmingHex).alphaComponent > 0.001 }

    /// The dimming color made opaque; a dark gray when none is set.
    private var solidColor: Color {
        let color = HexColor.nsColor(dimmingHex)
        return hasDimming
            ? Color(nsColor: color.withAlphaComponent(1))
            : Color(nsColor: NSColor(white: 0.16, alpha: 1))
    }
}

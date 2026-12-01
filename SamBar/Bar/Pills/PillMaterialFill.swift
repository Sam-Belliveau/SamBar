import AppKit
import SwiftUI

/// The surface under a pill: layered Liquid Glass (regular or clear) or a solid
/// color. Shared with the settings previews, so what you pick is what you get.
///
/// `dimming` is a wash laid over the glass, under the content; clear glass
/// without one gets Apple's suggested 35% black, since it is meant for busy
/// backgrounds where text would otherwise be hard to read.
struct PillMaterialFill<FillShape: Shape>: ViewModifier {
    let material: PillMaterial
    let dimmingHex: String
    let shape: FillShape
    let cornerRadius: CGFloat
    let isNotch: Bool
    var samplesWindowContent = false
    var refraction = 1.0

    func body(content: Content) -> some View {
        switch material {
        case .glass:
            content
                .background(dimming, in: shape)
                .background { glass(.regular) }
        case .clearGlass:
            content
                .background(hasDimming ? dimming : Color.black.opacity(0.35), in: shape)
                .background { glass(.clear) }
        case .solid:
            content.background(solidColor, in: shape)
        }
    }

    /// The glass view rounds all four corners, so a notch pill's glass extends
    /// below the screen edge, where the window cuts its bottom corners off.
    private func glass(_ kind: LayeredGlass.Kind) -> some View {
        LayeredGlass(
            kind: kind,
            cornerRadius: cornerRadius,
            refraction: refraction,
            samplesWindowContent: samplesWindowContent
        )
            .id(kind)
            .padding(.bottom, isNotch ? -cornerRadius : 0)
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

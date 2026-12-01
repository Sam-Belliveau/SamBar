import SwiftUI

/// The glass under a pill. Shared with the settings previews, so what they show
/// is what the bar draws.
///
/// Clear glass is highly translucent, so it gets the 35% black dimming layer
/// Apple recommends to keep content legible over bright backgrounds.
struct PillGlass<FillShape: Shape>: ViewModifier {
    let kind: LayeredGlass.Kind
    let shape: FillShape
    let cornerRadius: CGFloat
    let isNotch: Bool
    var samplesWindowContent = false
    var options = GlassOptions()

    func body(content: Content) -> some View {
        content
            .background(kind == .clear ? Color.black.opacity(0.35) : .clear, in: shape)
            .background {
                // The glass view rounds all four corners, so a notch pill's glass extends
                // below the screen edge, where the window cuts its bottom corners off.
                LayeredGlass(
                    kind: kind,
                    cornerRadius: cornerRadius,
                    options: options,
                    samplesWindowContent: samplesWindowContent
                )
                .padding(.bottom, isNotch ? -cornerRadius : 0)
            }
    }
}

import SwiftUI

/// The glass under one pill, drawn by the `samBarGlass` Metal shader from the
/// captured backdrop. Positions itself in the backdrop through the shared
/// coordinate space, every frame, so it stays right while pills animate.
struct SamBarGlassSurface: View {
    let feed: BackdropFeed
    let image: CGImage
    let cornerRadius: CGFloat
    let isNotch: Bool

    @Environment(StyleSettings.self) private var style

    var body: some View {
        let parameters = SamBarGlassParameters(
            backdrop: Image(decorative: image, scale: 1),
            noise: BlueNoise.texture.map { Image(decorative: $0, scale: 1) } ?? Image(decorative: image, scale: 1),
            backdropSize: feed.size,
            cornerRadius: cornerRadius,
            isNotch: isNotch,
            refraction: style.glassRefraction,
            frost: style.glassFrost,
            highlight: style.glassHighlight,
            dispersion: style.glassDispersion,
            tint: HexColor.color(style.tintHex)
        )
        Rectangle()
            .fill(.white)
            .visualEffect { content, proxy in
                content.layerEffect(
                    parameters.shader(frame: proxy.frame(in: .named(BackdropFeed.coordinateSpace))),
                    maxSampleOffset: .zero
                )
            }
            .allowsHitTesting(false)
    }
}

/// Everything the shader needs, gathered on the main actor so the per-frame
/// effect closure only does arithmetic.
struct SamBarGlassParameters: Sendable {
    let backdrop: Image
    /// Tileable blue noise that offsets the frost samples.
    let noise: Image
    let backdropSize: CGSize
    let cornerRadius: CGFloat
    let isNotch: Bool
    let refraction: Double
    let frost: Double
    let highlight: Double
    let dispersion: Double
    let tint: Color

    func shader(frame: CGRect) -> Shader {
        ShaderLibrary.samBarGlass(
            .image(backdrop),
            .image(noise),
            .float2(frame.origin),
            .float2(frame.size),
            .float2(backdropSize),
            .float(cornerRadius),
            .float(isNotch ? 1 : 0),
            .float(refraction),
            .float(frost),
            .float(highlight),
            .float(dispersion),
            .color(tint)
        )
    }
}

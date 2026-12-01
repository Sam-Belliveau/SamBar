import SwiftUI

/// An app's real icon, loaded in the background at exactly the pixel size drawn.
struct AppIconView: View {
    let bundleURL: URL?
    let size: CGFloat
    /// Scale the icon so its artwork, not its canvas, fills `size`.
    var fitsArtwork = false

    @Environment(\.displayScale) private var displayScale
    @State private var image: CGImage?

    /// macOS app icons are drawn on a 1024 pt canvas with an 824 pt body; the
    /// rest is transparent margin (and shadow) that would otherwise read as
    /// extra padding around every icon.
    private static let canvasPerBody: CGFloat = 1024.0 / 824.0

    private var canvas: CGFloat { fitsArtwork ? size * Self.canvasPerBody : size }
    private var pixels: Int { Int((canvas * displayScale).rounded()) }

    var body: some View {
        Group {
            if let image {
                Image(decorative: image, scale: displayScale)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: canvas, height: canvas)
            } else {
                RoundedRectangle(cornerRadius: size * 0.22, style: .continuous)
                    .fill(.quaternary)
            }
        }
        .frame(width: size, height: size)
        .task(id: "\(bundleURL?.path ?? "")@\(pixels)") {
            guard let bundleURL else { return }
            image = await AppIconLoader.shared.icon(for: bundleURL, pixels: pixels)
        }
    }
}

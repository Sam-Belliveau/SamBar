import SwiftUI

/// An app's real icon, loaded in the background at exactly the pixel size drawn.
struct AppIconView: View {
    let bundleURL: URL?
    let size: CGFloat

    @Environment(\.displayScale) private var displayScale
    @State private var image: CGImage?

    private var pixels: Int { Int((size * displayScale).rounded()) }

    var body: some View {
        Group {
            if let image {
                Image(decorative: image, scale: displayScale)
                    .resizable()
                    .interpolation(.high)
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

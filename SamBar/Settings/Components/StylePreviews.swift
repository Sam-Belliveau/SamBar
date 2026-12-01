import SwiftUI

/// A real desktop pill — the same views the bar draws — over the bottom of the
/// user's wallpaper, with a chosen placement and material. The wallpaper also
/// feeds SamBar Glass, so its preview runs the actual shader.
struct StylePreview: View {
    let placement: PillPlacement
    let material: PillMaterial

    @Environment(StyleSettings.self) private var style
    @State private var feed = BackdropFeed()
    @State private var wallpaper: CGImage?

    var body: some View {
        let metrics = BarMetrics(style: style, placement: placement)
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                backdrop(size: proxy.size)
                SampleDesktopPill()
                    .padding(.bottom, placement == .floating ? metrics.spacing : 0)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .coordinateSpace(.named(BackdropFeed.coordinateSpace))
            .task(id: PreviewKey(size: proxy.size, hasWallpaper: wallpaper != nil)) {
                feed.image = wallpaper.flatMap { Self.bottomCrop($0, toAspectOf: proxy.size) }
                feed.size = proxy.size
            }
        }
        .environment(\.backdropFeed, feed)
        .environment(\.pillStyleOverride, PillStyleOverride(placement: placement, material: material))
        .environment(\.barMetrics, metrics)
        .environment(\.barActions, BarActions())
        .barColorScheme()
        .allowsHitTesting(false)
        .task { wallpaper = await WallpaperThumbnail.shared.image() }
    }

    @ViewBuilder
    private func backdrop(size: CGSize) -> some View {
        if let image = feed.image {
            Image(decorative: image, scale: 1)
                .resizable()
                .frame(width: size.width, height: size.height)
        } else {
            LinearGradient(colors: [.indigo, .teal, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    /// The bottom strip of `image` with the same aspect ratio as `size`, so it
    /// can be stretched to fill the preview exactly and glass samples line up.
    static func bottomCrop(_ image: CGImage, toAspectOf size: CGSize) -> CGImage? {
        guard size.width > 0, size.height > 0 else { return nil }
        let width = CGFloat(image.width)
        let height = CGFloat(image.height)
        let aspect = size.width / size.height
        let rect = width / aspect <= height
            ? CGRect(x: 0, y: height - width / aspect, width: width, height: width / aspect)
            : CGRect(x: (width - height * aspect) / 2, y: 0, width: height * aspect, height: height)
        return image.cropping(to: rect.integral)
    }

    private struct PreviewKey: Hashable {
        let width: CGFloat
        let height: CGFloat
        let hasWallpaper: Bool

        init(size: CGSize, hasWallpaper: Bool) {
            width = size.width
            height = size.height
            self.hasWallpaper = hasWallpaper
        }
    }
}

/// Desktop 1 with three familiar apps, one of them visiting, drawn by `DesktopPill`.
private struct SampleDesktopPill: View {
    var body: some View {
        DesktopPill(desktop: Self.desktop, name: "", isExpanded: false) { _ in }
            .fixedSize()
    }

    /// Safari ships in the System cryptex rather than /Applications.
    private static let safariPath = "/System/Cryptexes/App/System/Applications/Safari.app"

    private static let desktop = Desktop(
        id: 0,
        uuid: "",
        number: 1,
        isActive: true,
        apps: [
            app(1, "com.apple.finder", "Finder", "/System/Library/CoreServices/Finder.app", visiting: false),
            app(2, "com.apple.Safari", "Safari", safariPath, visiting: true),
            app(3, "com.apple.iCal", "Calendar", "/System/Applications/Calendar.app", visiting: false),
        ]
    )

    private static func app(
        _ pid: pid_t,
        _ id: String,
        _ name: String,
        _ path: String,
        visiting: Bool
    ) -> DesktopApp {
        DesktopApp(
            pid: pid,
            bundleID: id,
            name: name,
            bundleURL: URL(filePath: path),
            windowIDs: [],
            recency: UInt64(10 - pid),
            assignedDesktop: visiting ? 2 : 1,
            isVisiting: visiting
        )
    }
}

/// "▢ ▢ ▢ ▢ ⋯": how many icons show before the rest collapse.
struct IconCollapsePreview: View {
    let count: Int

    private let colors: [Color] = [.blue, .green, .orange, .pink, .purple, .teal, .red, .yellow]

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(colors[index % colors.count].gradient)
                    .frame(width: 14, height: 14)
            }
            Image(systemName: "ellipsis").foregroundStyle(.secondary)
        }
    }
}

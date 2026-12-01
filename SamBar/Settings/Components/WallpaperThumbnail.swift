import AppKit
import ImageIO

/// A small copy of the main screen's desktop picture, so style previews show
/// materials over the user's real wallpaper. Decoded once, off the main thread.
actor WallpaperThumbnail {
    static let shared = WallpaperThumbnail()

    private var cached: CGImage?

    func image() -> CGImage? {
        if let cached { return cached }
        guard let url = Self.wallpaperURL() else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 1200,
        ]
        guard
            let source = CGImageSourceCreateWithURL(url as CFURL, nil),
            let image = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        else { return nil }
        cached = image
        return image
    }

    private static func wallpaperURL() -> URL? {
        guard let screen = NSScreen.screens.first(where: \.isMainDisplay) ?? NSScreen.screens.first else { return nil }
        return NSWorkspace.shared.desktopImageURL(for: screen)
    }
}

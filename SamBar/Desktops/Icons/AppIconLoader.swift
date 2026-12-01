import AppKit

/// Renders app icons off the main thread and keeps the recently used ones.
///
/// Icons are rasterised once per (app, pixel size), so drawing the bar never
/// touches the icon services again.
actor AppIconLoader {
    static let shared = AppIconLoader()

    private struct Key: Hashable {
        let path: String
        let pixels: Int
    }

    private let capacity = 256
    private var cache: [Key: CGImage] = [:]
    private var useOrder: [Key] = []

    func icon(for bundleURL: URL, pixels: Int) -> CGImage? {
        let key = Key(path: bundleURL.path, pixels: pixels)
        if let hit = cache[key] {
            markUsed(key)
            return hit
        }
        guard let image = render(path: key.path, pixels: pixels) else { return nil }
        cache[key] = image
        markUsed(key)
        evictIfNeeded()
        return image
    }

    private func render(path: String, pixels: Int) -> CGImage? {
        let icon = NSWorkspace.shared.icon(forFile: path)
        var rect = CGRect(x: 0, y: 0, width: pixels, height: pixels)
        return unsafe icon.cgImage(forProposedRect: &rect, context: nil, hints: nil)
    }

    private func markUsed(_ key: Key) {
        useOrder.removeAll { $0 == key }
        useOrder.append(key)
    }

    private func evictIfNeeded() {
        while useOrder.count > capacity {
            cache[useOrder.removeFirst()] = nil
        }
    }
}

import CoreGraphics
import Foundation

/// A normal-level window of some app, from the public window list.
struct WindowRecord: Sendable, Equatable {
    let id: CGWindowID
    let ownerPID: pid_t
    let bounds: CGRect
}

enum WindowList {
    /// What the WindowServer says about one window. Owner and level never
    /// change, so callers may cache these (see `WindowCatalog`).
    struct Description: Sendable, Equatable {
        let ownerPID: pid_t
        let layer: Int
        let alpha: Double
        let bounds: CGRect

        /// A normal-level, visible window large enough to be a real document window.
        func record(_ id: CGWindowID, minimumEdge: CGFloat = 40) -> WindowRecord? {
            guard layer == 0, alpha > 0, bounds.width >= minimumEdge, bounds.height >= minimumEdge else { return nil }
            return WindowRecord(id: id, ownerPID: ownerPID, bounds: bounds)
        }
    }

    /// Describes only the given windows, far cheaper than listing every window.
    static func describe(_ ids: [CGWindowID]) -> [CGWindowID: Description] {
        guard !ids.isEmpty else { return [:] }
        // The array holds raw window numbers, not CFNumbers.
        var values = unsafe ids.map { unsafe UnsafeRawPointer(bitPattern: UInt($0)) }
        guard
            let array = unsafe CFArrayCreate(nil, &values, values.count, nil),
            let info = CGWindowListCreateDescriptionFromArray(array) as? [[String: Any]]
        else { return [:] }
        var result: [CGWindowID: Description] = [:]
        for entry in info {
            guard
                let id = entry[kCGWindowNumber as String] as? CGWindowID,
                let pid = entry[kCGWindowOwnerPID as String] as? pid_t,
                let boundsDictionary = entry[kCGWindowBounds as String] as? NSDictionary,
                let bounds = CGRect(dictionaryRepresentation: boundsDictionary)
            else { continue }
            result[id] = Description(
                ownerPID: pid,
                layer: entry[kCGWindowLayer as String] as? Int ?? 0,
                alpha: entry[kCGWindowAlpha as String] as? Double ?? 1,
                bounds: bounds
            )
        }
        return result
    }

    /// Windows at the normal level, large enough to be real document windows.
    /// Includes windows on every desktop, not only the visible one. Expensive
    /// for the WindowServer: only a fallback when SkyLight can't list by space.
    static func normalWindows(minimumEdge: CGFloat = 40) -> [WindowRecord] {
        let options: CGWindowListOption = [.optionAll, .excludeDesktopElements]
        guard let info = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
            return []
        }
        return info.compactMap { record(from: $0, minimumEdge: minimumEdge) }
    }

    private static func record(from entry: [String: Any], minimumEdge: CGFloat) -> WindowRecord? {
        let normalLayer = 0
        guard
            entry[kCGWindowLayer as String] as? Int == normalLayer,
            (entry[kCGWindowAlpha as String] as? Double ?? 1) > 0,
            let id = entry[kCGWindowNumber as String] as? CGWindowID,
            let pid = entry[kCGWindowOwnerPID as String] as? pid_t,
            let boundsDictionary = entry[kCGWindowBounds as String] as? NSDictionary,
            let bounds = CGRect(dictionaryRepresentation: boundsDictionary),
            bounds.width >= minimumEdge, bounds.height >= minimumEdge
        else { return nil }
        return WindowRecord(id: id, ownerPID: pid, bounds: bounds)
    }
}

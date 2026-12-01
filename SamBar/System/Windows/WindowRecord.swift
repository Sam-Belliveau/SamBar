import CoreGraphics
import Foundation

/// A normal-level window of some app, from the public window list.
struct WindowRecord: Sendable, Equatable {
    let id: CGWindowID
    let ownerPID: pid_t
    let bounds: CGRect
}

enum WindowList {
    /// Windows at the normal level, large enough to be real document windows.
    /// Includes windows on every desktop, not only the visible one.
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

import CoreGraphics
import Foundation

/// Turns raw WindowServer data into a `DesktopsSnapshot`. Pure, so the rules
/// for which windows count and when an app is "visiting" are unit-testable.
struct SnapshotBuilder {
    let displays: [ManagedDisplay]
    let windows: [WindowRecord]
    /// Space IDs of each window in `windows`.
    let windowSpaces: [CGWindowID: [UInt64]]
    let apps: [pid_t: RunningApp]
    let recency: [pid_t: UInt64]
    let resolver: AssignmentResolver

    func build() -> DesktopsSnapshot {
        let desktopCount = displays.reduce(0) { $0 + $1.spaces.count { $0.kind == .desktop } }
        let windowsBySpace = groupWindowsBySpace()
        var number = 0
        let built = displays.map { display in
            let desktops = display.spaces.filter { $0.kind == .desktop }.map { space in
                number += 1
                return Desktop(
                    id: space.id,
                    uuid: space.uuid,
                    number: number,
                    isActive: space.id == display.currentSpaceID,
                    apps: makeApps(windowsBySpace[space.id] ?? [], desktopNumber: number, desktopCount: desktopCount)
                )
            }
            let current = display.spaces.first { $0.id == display.currentSpaceID }
            return DisplayDesktops(
                id: display.identifier,
                desktops: desktops,
                showsFullScreenApp: current?.kind == .fullscreen
            )
        }
        return DesktopsSnapshot(displays: built, isAvailable: true)
    }

    /// Windows that sit on exactly one space, in front-to-back order.
    /// Windows on every space (sticky) or on none (hidden/minimised) are skipped.
    private func groupWindowsBySpace() -> [UInt64: [WindowRecord]] {
        var result: [UInt64: [WindowRecord]] = [:]
        for window in windows where apps[window.ownerPID] != nil {
            guard let spaces = windowSpaces[window.id], spaces.count == 1, let space = spaces.first else { continue }
            result[space, default: []].append(window)
        }
        return result
    }

    private func makeApps(_ windows: [WindowRecord], desktopNumber: Int, desktopCount: Int) -> [DesktopApp] {
        var order: [pid_t] = []
        var windowIDs: [pid_t: [CGWindowID]] = [:]
        for window in windows {
            if windowIDs[window.ownerPID] == nil { order.append(window.ownerPID) }
            windowIDs[window.ownerPID, default: []].append(window.id)
        }
        return order.compactMap { pid in
            guard let app = apps[pid] else { return nil }
            let assigned = resolver.desktop(forBundleID: app.bundleID, name: app.name)
            return DesktopApp(
                pid: pid,
                bundleID: app.bundleID,
                name: app.name,
                bundleURL: app.bundleURL,
                windowIDs: windowIDs[pid] ?? [],
                recency: recency[pid] ?? 0,
                assignedDesktop: assigned,
                isVisiting: Self.isVisiting(assigned: assigned, current: desktopNumber, desktopCount: desktopCount)
            )
        }
    }

    /// Visiting means assigned to a *different, existing* desktop. Apps assigned to
    /// all desktops, or to a desktop that doesn't exist right now, never visit.
    static func isVisiting(assigned: Int?, current: Int, desktopCount: Int) -> Bool {
        guard let assigned, assigned != DesktopGroup.allDesktops else { return false }
        return assigned != current && assigned <= desktopCount
    }
}

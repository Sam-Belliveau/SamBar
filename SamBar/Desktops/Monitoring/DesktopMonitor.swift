import CoreGraphics
import Foundation
import OSLog

/// Scans windows and spaces off the main thread and publishes a new
/// `DesktopsSnapshot` whenever the result differs from the last one.
///
/// Scans run immediately on workspace events (see `WorkspaceEventRelay`) and
/// otherwise every `scanInterval`, because macOS announces neither window moves
/// between desktops nor new windows. Polling also makes the bar self-healing:
/// it can never get stuck showing stale state the way SketchyBar could.
actor DesktopMonitor {
    nonisolated let snapshots: AsyncStream<DesktopsSnapshot>
    private let continuation: AsyncStream<DesktopsSnapshot>.Continuation

    private var apps: [pid_t: RunningApp] = [:]
    private var recency: [pid_t: UInt64] = [:]
    private var recencyCounter: UInt64 = 0
    private var resolver = AssignmentResolver.empty
    private var scanInterval = Duration.seconds(1)
    private var latest: DesktopsSnapshot?
    private var catalog = WindowCatalog()
    private var pollTask: Task<Void, Never>?

    init() {
        (snapshots, continuation) = AsyncStream.makeStream(bufferingPolicy: .bufferingNewest(1))
    }

    func start() {
        guard pollTask == nil else { return }
        pollTask = Task { await pollForever() }
    }

    func stop() {
        pollTask?.cancel()
        pollTask = nil
    }

    // MARK: Inputs

    func setRunningApps(_ running: [RunningApp]) {
        apps = Dictionary(running.map { ($0.pid, $0) }) { first, _ in first }
        recency = recency.filter { apps[$0.key] != nil }
        scan()
    }

    func noteActivated(_ pid: pid_t) {
        recencyCounter += 1
        recency[pid] = recencyCounter
        scan()
    }

    func setResolver(_ resolver: AssignmentResolver) {
        self.resolver = resolver
        scan()
    }

    func setScanInterval(_ seconds: Double) {
        scanInterval = .milliseconds(Int(max(seconds, 0.25) * 1000))
    }

    // MARK: Scanning

    func scan() {
        let snapshot = makeSnapshot()
        guard snapshot != latest else { return }
        latest = snapshot
        continuation.yield(snapshot)
    }

    private func pollForever() async {
        while !Task.isCancelled {
            scan()
            try? await Task.sleep(for: scanInterval, tolerance: scanInterval / 4)
        }
    }

    private func makeSnapshot() -> DesktopsSnapshot {
        guard let skyLight = SkyLight.shared else {
            return DesktopsSnapshot(displays: [], isAvailable: false)
        }
        let displays = skyLight.managedDisplays()
        let (windows, spaces) = windowsBySpace(displays, skyLight: skyLight) ?? fullWindowList(skyLight: skyLight)
        return SnapshotBuilder(
            displays: displays,
            windows: windows,
            windowSpaces: spaces,
            apps: apps,
            recency: recency,
            resolver: resolver
        ).build()
    }

    /// Asks each space for its windows: one cheap WindowServer call per space,
    /// describing only windows not seen before.
    private func windowsBySpace(
        _ displays: [ManagedDisplay],
        skyLight: SkyLight
    ) -> ([WindowRecord], [CGWindowID: [UInt64]])? {
        var spacesOfWindow: [CGWindowID: [UInt64]] = [:]
        var order: [CGWindowID] = []
        for space in displays.flatMap(\.spaces) {
            guard let ids = skyLight.windows(onSpace: space.id) else { return nil }
            for id in ids {
                if spacesOfWindow[id] == nil { order.append(id) }
                spacesOfWindow[id, default: []].append(space.id)
            }
        }
        let windows = catalog.records(for: order).filter { apps[$0.ownerPID] != nil }
        return (windows, spacesOfWindow)
    }

    /// The fallback: every window on the system, then the spaces of each.
    private func fullWindowList(skyLight: SkyLight) -> ([WindowRecord], [CGWindowID: [UInt64]]) {
        let windows = WindowList.normalWindows().filter { apps[$0.ownerPID] != nil && skyLight.isOrderedIn($0.id) }
        return (windows, Dictionary(uniqueKeysWithValues: windows.map { ($0.id, skyLight.spaces(of: $0.id)) }))
    }
}

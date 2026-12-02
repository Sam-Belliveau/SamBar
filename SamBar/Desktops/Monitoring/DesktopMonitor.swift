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
        let windows = WindowList.normalWindows().filter { apps[$0.ownerPID] != nil && skyLight.isOrderedIn($0.id) }
        let spaces = Dictionary(uniqueKeysWithValues: windows.map { ($0.id, skyLight.spaces(of: $0.id)) })
        return SnapshotBuilder(
            displays: skyLight.managedDisplays(),
            windows: windows,
            windowSpaces: spaces,
            apps: apps,
            recency: recency,
            resolver: resolver
        ).build()
    }
}

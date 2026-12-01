import Observation

/// The main-thread mirror of the latest desktop snapshot, read by the bar views.
@MainActor
@Observable
final class DesktopsModel {
    private(set) var snapshot = DesktopsSnapshot.empty
    /// "Switch to Desktop N" shortcuts by desktop number.
    private(set) var shortcuts: [Int: KeyCombo] = [:]

    @ObservationIgnored let monitor: DesktopMonitor
    @ObservationIgnored private var listener: Task<Void, Never>?

    init(monitor: DesktopMonitor) {
        self.monitor = monitor
    }

    func start() {
        reloadShortcuts()
        listener = Task { [weak self, monitor] in
            for await snapshot in monitor.snapshots {
                self?.apply(snapshot)
            }
        }
    }

    /// Re-reads Mission Control shortcuts (after the user changes them).
    func reloadShortcuts() {
        let current = MissionControlShortcuts.current()
        if current != shortcuts { shortcuts = current }
    }

    func isActive(_ desktopID: Desktop.ID) -> Bool {
        snapshot.allDesktops.first { $0.id == desktopID }?.isActive == true
    }

    private func apply(_ next: DesktopsSnapshot) {
        let layoutChanged = next.allDesktops.map(\.id) != snapshot.allDesktops.map(\.id)
        snapshot = next
        if layoutChanged { reloadShortcuts() }
    }
}

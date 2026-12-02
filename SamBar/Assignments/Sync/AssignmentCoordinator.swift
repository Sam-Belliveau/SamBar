import CoreData
import Foundation
import Observation
import OSLog
import SwiftData

/// Owns Desktop Assignments at runtime: freezes the rules for the desktop monitor
/// (for the "visiting" dot) and keeps macOS's own assignment table in step with them.
///
/// The Dock only reads that table when it launches, so applying changes restarts
/// it. To keep that rare, edits are debounced and nothing is written when the
/// live table already matches.
@MainActor
@Observable
final class AssignmentCoordinator {
    enum Status: Equatable {
        case waitingForDesktops
        case inSync
        case pending(changes: Int)
        case applying
    }

    private(set) var status = Status.waitingForDesktops
    private(set) var resolver = AssignmentResolver.empty

    @ObservationIgnored private let store: SettingsStore
    @ObservationIgnored private let desktops: DesktopsModel
    @ObservationIgnored private let debouncer = Debouncer(delay: .seconds(3))
    @ObservationIgnored private var tasks: [Task<Void, Never>] = []

    init(store: SettingsStore, desktops: DesktopsModel) {
        self.store = store
        self.desktops = desktops
    }

    func start() {
        rebuildResolver()
        let saves = NotificationCenter.default.notifications(named: ModelContext.didSave)
        tasks.append(Task { [weak self] in
            for await _ in saves.map({ _ in () }) {
                self?.rulesDidChange()
            }
        })
        tasks.append(ObservationTracking.track { [desktops] in
            desktops.snapshot.allDesktops.map(\.uuid)
        } onChange: { [weak self] _ in
            self?.scheduleSync()
        })
        tasks.append(ObservationTracking.track { [store] in
            store.general.assignmentSyncMode
        } onChange: { [weak self] _ in
            self?.scheduleSync()
        })
    }

    /// Applies SamBar's rules to macOS now, regardless of the sync mode.
    func applyNow() async {
        await sync(force: true)
    }

    /// Applies SamBar's rules and restarts the Dock even when nothing changed,
    /// because the Dock sometimes stops honouring assignments until it relaunches.
    func restartDock() async {
        if await !sync(force: true) {
            DockProcess.restart()
        }
    }

    /// Imports macOS's current assignments as rules. Returns how many apps were added.
    @discardableResult
    func importFromSystem() async -> Int {
        let installed = await InstalledAppScanner.shared.apps()
        let numbers = Dictionary(desktops.snapshot.allDesktops.map { ($0.uuid, $0.number) }) { first, _ in first }
        let count = SystemAssignmentImporter.importBindings(
            SpacesAppBindings.current(),
            desktopNumbers: numbers,
            installed: installed,
            into: store.context
        )
        store.general.hasImportedSystemAssignments = true
        store.save()
        rebuildResolver()
        return count
    }

    // MARK: Private

    private func rulesDidChange() {
        rebuildResolver()
        scheduleSync()
    }

    private func rebuildResolver() {
        let groups = (try? store.context.fetch(FetchDescriptor<DesktopGroup>())) ?? []
        let next = AssignmentResolver(groups: groups)
        guard next != resolver else { return }
        resolver = next
        Task { [monitor = desktops.monitor] in await monitor.setResolver(next) }
    }

    private func scheduleSync() {
        debouncer.schedule { [weak self] in await self?.sync(force: false) }
    }

    /// Returns whether it restarted the Dock.
    @discardableResult
    private func sync(force: Bool) async -> Bool {
        let numbered = desktops.snapshot.allDesktops
        guard !numbered.isEmpty else {
            status = .waitingForDesktops
            return false
        }
        if !store.general.hasImportedSystemAssignments {
            let count = await importFromSystem()
            Logger.assignments.info("Imported \(count) existing macOS desktop assignments")
        }
        let current = SpacesAppBindings.current()
        let desired = BindingsPlanner.bindings(
            resolver: resolver,
            installed: await InstalledAppScanner.shared.apps(),
            desktopUUIDs: Dictionary(numbered.map { ($0.number, $0.uuid) }) { first, _ in first },
            preservingUnknownFrom: current
        )
        let changes = BindingsPlanner.changeCount(from: current, to: desired)
        status = changes == 0 ? .inSync : .pending(changes: changes)
        guard changes > 0, force || store.general.assignmentSyncMode == .automatic else { return false }
        status = .applying
        SpacesAppBindings.replace(with: desired)
        DockProcess.restart()
        status = .inSync
        return true
    }
}

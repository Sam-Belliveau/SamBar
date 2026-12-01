import CoreData
import Foundation
import Observation
import OSLog
import SwiftData

/// The single source of truth for every setting.
///
/// Views and services read the `@Model` objects held here directly, so an edit
/// in the settings window reaches the bar in the same frame. The store's only
/// job beyond holding them is keeping each singleton unique when iCloud merges
/// in a copy from another Mac.
@MainActor
@Observable
final class SettingsStore {
    let container: ModelContainer
    private(set) var general: GeneralSettings
    private(set) var style: StyleSettings
    private(set) var desktops: DesktopSettings
    private(set) var calendar: CalendarSettings

    @ObservationIgnored private var remoteChangeTask: Task<Void, Never>?

    var context: ModelContext { container.mainContext }

    init(container: ModelContainer) {
        self.container = container
        let context = container.mainContext
        general = Self.resolveSingleton(in: context)
        style = Self.resolveSingleton(in: context)
        desktops = Self.resolveSingleton(in: context)
        calendar = Self.resolveSingleton(in: context)
        DesktopGroupMerger.mergeDuplicates(in: context)
        save()
        observeRemoteChanges()
    }

    func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            Logger.persistence.error("Saving settings failed: \(error)")
        }
    }

    /// Settings pages that offer "Restore Defaults".
    enum ResettableSection {
        case style
        case desktops
    }

    /// Replaces a page's settings row with a fresh one holding the defaults.
    func restoreDefaults(_ section: ResettableSection) {
        switch section {
        case .style: style = replaceWithDefaults(style)
        case .desktops: desktops = replaceWithDefaults(desktops)
        }
        save()
    }

    private func replaceWithDefaults<Model: SingletonModel>(_ current: Model) -> Model {
        context.delete(current)
        let fresh = Model()
        context.insert(fresh)
        return fresh
    }

    /// Re-resolves singletons after CloudKit imports rows from another device.
    private func observeRemoteChanges() {
        remoteChangeTask = Task { [weak self] in
            let changes = NotificationCenter.default.notifications(named: .NSPersistentStoreRemoteChange)
            for await _ in changes.map({ _ in () }) {
                self?.reconcile()
            }
        }
    }

    private func reconcile() {
        general = Self.resolveSingleton(in: context)
        style = Self.resolveSingleton(in: context)
        desktops = Self.resolveSingleton(in: context)
        calendar = Self.resolveSingleton(in: context)
        DesktopGroupMerger.mergeDuplicates(in: context)
        save()
    }

    /// Returns the surviving row of `Model`, deleting duplicates or creating it.
    private static func resolveSingleton<Model: SingletonModel>(in context: ModelContext) -> Model {
        let rows = (try? context.fetch(FetchDescriptor<Model>())) ?? []
        let ordered = rows.sorted(by: Model.survivorOrder)
        guard let survivor = ordered.first else {
            let created = Model()
            context.insert(created)
            return created
        }
        for duplicate in ordered.dropFirst() {
            context.delete(duplicate)
        }
        return survivor
    }
}

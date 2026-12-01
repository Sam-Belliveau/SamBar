import Foundation
import SwiftData

/// Every change the Desktop Assignments page makes to the rules. Each edit is
/// saved straight away, which tells `AssignmentCoordinator` to re-sync.
@MainActor
struct AssignmentEditor {
    let context: ModelContext

    /// The group for `number`, created on first use.
    func group(for number: Int) -> DesktopGroup {
        let descriptor = FetchDescriptor<DesktopGroup>(predicate: #Predicate { $0.desktopNumber == number })
        let existing = try? context.fetch(descriptor)
        if let group = existing?.first { return group }
        let group = DesktopGroup(desktopNumber: number)
        context.insert(group)
        return group
    }

    func rename(desktop number: Int, to name: String) {
        group(for: number).name = name
        save()
    }

    func addApp(_ app: InstalledApp, to number: Int) {
        removeExistingRules(forBundleID: app.bundleID)
        insert(AssignmentRule(kind: .application, value: app.bundleID, displayName: app.name), into: number)
    }

    func addPattern(to number: Int) {
        insert(AssignmentRule(kind: .pattern, value: ""), into: number)
    }

    /// Moves the dragged rules (identified by UUID strings) onto desktop `number`.
    func move(_ ruleIDs: [String], to number: Int) {
        let ids = Set(ruleIDs.compactMap(UUID.init(uuidString:)))
        let rules = (try? context.fetch(FetchDescriptor<AssignmentRule>())) ?? []
        let target = group(for: number)
        for rule in rules where ids.contains(rule.uuid) {
            rule.group = target
        }
        save()
    }

    func delete(_ rule: AssignmentRule) {
        context.delete(rule)
        save()
    }

    func save() {
        try? context.save()
    }

    private func insert(_ rule: AssignmentRule, into number: Int) {
        context.insert(rule)
        rule.group = group(for: number)
        save()
    }

    /// An app lives on one desktop only, so adding it elsewhere moves it.
    private func removeExistingRules(forBundleID bundleID: String) {
        let rules = (try? context.fetch(FetchDescriptor<AssignmentRule>())) ?? []
        for rule in rules where rule.kind == .application && rule.value.lowercased() == bundleID.lowercased() {
            context.delete(rule)
        }
    }
}

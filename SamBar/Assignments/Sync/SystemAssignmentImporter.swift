import SwiftData

/// Copies macOS's current "Assign To Desktop" table into SamBar's rules, so
/// switching to SamBar never loses existing assignments.
@MainActor
enum SystemAssignmentImporter {
    /// - Returns: The number of apps imported.
    @discardableResult
    static func importBindings(
        _ bindings: [String: String],
        desktopNumbers: [String: Int],
        installed: [InstalledApp],
        into context: ModelContext
    ) -> Int {
        let names = Dictionary(installed.map { ($0.bundleID.lowercased(), $0.name) }) { first, _ in first }
        var groups = Dictionary(
            ((try? context.fetch(FetchDescriptor<DesktopGroup>())) ?? []).map { ($0.desktopNumber, $0) }
        ) { first, _ in first }
        let existing = Set(groups.values.flatMap { $0.rules ?? [] }.map { $0.value.lowercased() })
        var imported = 0
        for (bundleID, target) in bindings.sorted(by: { $0.key < $1.key }) where !existing.contains(bundleID) {
            let number = target == SpacesAppBindings.allDesktops ? DesktopGroup.allDesktops : desktopNumbers[target]
            guard let number else { continue }
            let group = groups[number] ?? {
                let created = DesktopGroup(desktopNumber: number)
                context.insert(created)
                groups[number] = created
                return created
            }()
            let rule = AssignmentRule(kind: .application, value: bundleID, displayName: names[bundleID] ?? bundleID)
            context.insert(rule)
            rule.group = group
            imported += 1
        }
        return imported
    }
}

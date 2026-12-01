import SwiftData

/// Collapses desktop groups that share a desktop number (possible after an
/// iCloud merge) into the oldest one, keeping every rule.
enum DesktopGroupMerger {
    @MainActor
    static func mergeDuplicates(in context: ModelContext) {
        let groups = (try? context.fetch(FetchDescriptor<DesktopGroup>())) ?? []
        let byNumber = Dictionary(grouping: groups, by: \.desktopNumber)
        for duplicates in byNumber.values where duplicates.count > 1 {
            let ordered = duplicates.sorted { ($0.createdAt, $0.tieBreaker) < ($1.createdAt, $1.tieBreaker) }
            guard let survivor = ordered.first else { continue }
            for loser in ordered.dropFirst() {
                for rule in loser.rules ?? [] {
                    rule.group = survivor
                }
                if survivor.name.isEmpty { survivor.name = loser.name }
                context.delete(loser)
            }
        }
    }
}

import Foundation
import SwiftData

/// One desktop's entry in Desktop Assignments: its name and the apps that live on it.
@Model
final class DesktopGroup {
    /// Mission Control desktop number, counted from 1. `0` means every desktop.
    var desktopNumber = 1
    var name = ""
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    @Relationship(deleteRule: .cascade, inverse: \AssignmentRule.group)
    var rules: [AssignmentRule]? = []

    init(desktopNumber: Int, name: String = "") {
        self.desktopNumber = desktopNumber
        self.name = name
    }

    static let allDesktops = 0
}

extension DesktopGroup {
    /// Apps first (by name), then patterns (in the order they were added).
    var sortedRules: [AssignmentRule] {
        let all = rules ?? []
        let apps = all.filter { $0.kind == .application }.sorted { $0.sortKey < $1.sortKey }
        let patterns = all.filter { $0.kind == .pattern }.sorted { $0.sortKey < $1.sortKey }
        return apps + patterns
    }
}

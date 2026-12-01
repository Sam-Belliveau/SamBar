import Foundation
import SwiftData

/// "Apps matching this go on that desktop."
@Model
final class AssignmentRule {
    /// Stable identity for drag and drop between desktops.
    var uuid = UUID()
    var kind = AssignmentRuleKind.application
    /// A bundle identifier, or a regular expression for `.pattern` rules.
    var value = ""
    /// The app's name at the time it was added, shown when the app is not installed.
    var displayName = ""
    var createdAt = Date.now
    var group: DesktopGroup?

    init(kind: AssignmentRuleKind, value: String, displayName: String = "") {
        self.kind = kind
        self.value = value
        self.displayName = displayName
    }
}

extension AssignmentRule {
    /// Orders apps by name and patterns by when they were added.
    var sortKey: String {
        kind == .application ? displayName.lowercased() : createdAt.timeIntervalSinceReferenceDate.description
    }
}

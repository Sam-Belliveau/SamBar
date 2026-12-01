import Foundation
import SwiftData

/// "Apps matching this go on that desktop."
@Model
final class AssignmentRule {
    /// Stable identity for drag and drop between desktops.
    var uuid = UUID()
    var kindRaw = AssignmentRuleKind.application.rawValue
    /// A bundle identifier, or a regular expression for `.pattern` rules.
    var value = ""
    /// The app's name at the time it was added, shown when the app is not installed.
    var displayName = ""
    var createdAt = Date.now
    var group: DesktopGroup?

    init(kind: AssignmentRuleKind, value: String, displayName: String = "") {
        kindRaw = kind.rawValue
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

/// Typed access to options stored as raw strings. Persisting the raw value
/// (instead of the enum) lets schema migrations add options safely: a missing
/// or unrecognised value reads as the default rather than failing to decode.
extension AssignmentRule {
    var kind: AssignmentRuleKind {
        get { AssignmentRuleKind(rawValue: kindRaw) ?? .application }
        set { kindRaw = newValue.rawValue }
    }
}

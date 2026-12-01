/// What an assignment rule matches.
enum AssignmentRuleKind: String, Codable, CaseIterable, Sendable {
    /// One app, by bundle identifier.
    case application
    /// A regular expression tested against each installed app's bundle identifier and name.
    case pattern
}

/// Whether macOS's own "Assign To Desktop" table is kept in step with SamBar's.
enum AssignmentSyncMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case automatic
    case manual

    var id: Self { self }
    var title: String {
        switch self {
        case .automatic: "Automatically"
        case .manual: "Only When I Click Apply"
        }
    }
}

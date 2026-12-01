import Foundation

/// Answers "which desktop does this app belong on?" from a frozen copy of the
/// Desktop Assignments rules, so background code can use it without touching SwiftData.
///
/// Explicit app rules always win over patterns; among patterns, the lowest
/// desktop number wins (then the oldest rule).
struct AssignmentResolver: Sendable, Equatable {
    struct Pattern: Sendable, Equatable {
        let desktop: Int
        let source: String
    }

    static let empty = Self(explicit: [:], patterns: [])

    /// Lowercased bundle ID → desktop number (`0` = all desktops).
    let explicit: [String: Int]
    let patterns: [Pattern]
    private let compiled: [(desktop: Int, regex: NSRegularExpression)]

    init(explicit: [String: Int], patterns: [Pattern]) {
        self.explicit = explicit
        self.patterns = patterns
        compiled = patterns.compactMap { pattern in
            let regex = try? NSRegularExpression(pattern: pattern.source, options: [.caseInsensitive])
            return regex.map { (pattern.desktop, $0) }
        }
    }

    var isEmpty: Bool { explicit.isEmpty && patterns.isEmpty }

    func desktop(forBundleID bundleID: String, name: String) -> Int? {
        if let desktop = explicit[bundleID.lowercased()] {
            return desktop
        }
        return compiled.first { Self.matches($0.regex, bundleID) || Self.matches($0.regex, name) }?.desktop
    }

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.explicit == rhs.explicit && lhs.patterns == rhs.patterns
    }

    static func matches(_ regex: NSRegularExpression, _ text: String) -> Bool {
        regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }
}

extension AssignmentResolver {
    /// Freezes the rules held in SwiftData.
    @MainActor
    init(groups: [DesktopGroup]) {
        var explicit: [String: Int] = [:]
        var patterns: [Pattern] = []
        for group in groups.sorted(by: { $0.desktopNumber < $1.desktopNumber }) {
            for rule in group.sortedRules where !rule.value.isEmpty {
                switch rule.kind {
                case .application:
                    let key = rule.value.lowercased()
                    if explicit[key] == nil { explicit[key] = group.desktopNumber }
                case .pattern:
                    patterns.append(Pattern(desktop: group.desktopNumber, source: rule.value))
                }
            }
        }
        self.init(explicit: explicit, patterns: patterns)
    }
}

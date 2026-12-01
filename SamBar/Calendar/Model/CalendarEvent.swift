import Foundation

/// Where an event or calendar came from.
enum CalendarProvider: String, Sendable, Hashable {
    /// Calendars configured in macOS (iCloud, Exchange, Google via Internet Accounts…).
    case system
    /// Google Calendar, signed in directly from SamBar.
    case google
}

/// One upcoming event, independent of where it came from.
struct CalendarEvent: Sendable, Hashable, Identifiable {
    let id: String
    let title: String
    let start: Date
    let end: Date
    let isAllDay: Bool
    let calendarID: String
    let provider: CalendarProvider
    /// Google's web page for the event, when known.
    let webURL: URL?
    /// One occurrence of a repeating event; `id` is then shared by every occurrence.
    var isRecurring = false

    func isInProgress(at now: Date) -> Bool { start <= now && now < end }
    func hasEnded(at now: Date) -> Bool { end <= now }
}

/// A calendar that can be shown or hidden in settings.
struct CalendarInfo: Sendable, Hashable, Identifiable {
    let id: String
    let title: String
    let account: String
    let colorHex: String
    let provider: CalendarProvider
}

/// Something stopping events from showing, surfaced in the bar and in settings.
enum CalendarProblem: Sendable, Hashable {
    case systemAccessDenied
    case googleNotConfigured
    case googleSignedOut
    case googleFailed(String)

    var message: String {
        switch self {
        case .systemAccessDenied: "Calendar access is off"
        case .googleNotConfigured: "Google Client ID missing"
        case .googleSignedOut: "Sign in to Google"
        case let .googleFailed(reason): "Google: \(reason)"
        }
    }
}

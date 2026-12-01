import Foundation

/// How an event's time is written in its pill.
enum EventTimeStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    /// "In 48m", "1h 5m Left", then clock times for later events.
    case relative
    /// Always the clock time, e.g. "1:25 PM".
    case clock

    var id: Self { self }
    var title: String {
        switch self {
        case .relative: "Relative (In 48m)"
        case .clock: "Clock Time (1:25 PM)"
        }
    }
}

/// When long event titles scroll.
enum MarqueeMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case always
    case onHover
    case off

    var id: Self { self }
    var title: String {
        switch self {
        case .always: "Always"
        case .onHover: "On Hover"
        case .off: "Never (Truncate)"
        }
    }
}

/// What clicking an event opens.
enum CalendarClickAction: String, Codable, CaseIterable, Identifiable, Sendable {
    case calendarApp
    case googleCalendarWeb

    var id: Self { self }
    var title: String {
        switch self {
        case .calendarApp: "Calendar App"
        case .googleCalendarWeb: "Google Calendar in Browser"
        }
    }
}

/// Whether clock times use 12 or 24 hours. Following the system is the default,
/// since macOS already has this setting.
enum ClockFormat: String, Codable, CaseIterable, Identifiable, Sendable {
    case system
    case twelveHour
    case twentyFourHour

    var id: Self { self }
    var title: String {
        switch self {
        case .system: "System Setting"
        case .twelveHour: "12-Hour"
        case .twentyFourHour: "24-Hour"
        }
    }

    /// Whether times should be written with 24 hours.
    var usesTwentyFourHours: Bool {
        switch self {
        case .twelveHour: false
        case .twentyFourHour: true
        case .system:
            // "j" asks for the user's preferred hour symbol: "H" means 24-hour.
            DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current)?.contains("H") == true
        }
    }
}

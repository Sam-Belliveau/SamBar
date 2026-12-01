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

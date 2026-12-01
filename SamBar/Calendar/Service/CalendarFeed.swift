/// What the calendar service last fetched.
struct CalendarFeed: Sendable, Equatable {
    static let empty = Self(events: [], calendars: [], problems: [])

    /// Upcoming events from visible calendars, soonest first.
    let events: [CalendarEvent]
    /// Every calendar the enabled sources offer, for the settings list.
    let calendars: [CalendarInfo]
    let problems: [CalendarProblem]
}

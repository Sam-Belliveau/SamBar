import Foundation

/// Merges what each source returned into one feed: hides unwanted calendars and
/// all-day events, drops duplicates, sorts by start, and caps the count.
enum CalendarFeedAssembler {
    struct Part: Sendable {
        var events: [CalendarEvent] = []
        var calendars: [CalendarInfo] = []
        var problem: CalendarProblem?
    }

    static func assemble(_ parts: [Part], query: CalendarQuery, now: Date = .now) -> CalendarFeed {
        var seen = Set<String>()
        let events = parts
            .flatMap(\.events)
            .filter { !query.hiddenCalendarIDs.contains($0.calendarID) }
            .filter { query.includesAllDayEvents || !$0.isAllDay }
            .filter { !$0.hasEnded(at: now) }
            .sorted { ($0.start, $0.title) < ($1.start, $1.title) }
            .filter { seen.insert("\($0.start.timeIntervalSince1970)|\($0.title)").inserted }
        return CalendarFeed(
            events: Array(events.prefix(max(query.maxEvents, 0))),
            calendars: parts.flatMap(\.calendars),
            problems: parts.compactMap(\.problem)
        )
    }
}

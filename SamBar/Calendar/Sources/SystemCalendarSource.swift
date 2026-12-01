import AppKit
import EventKit

/// Events from every calendar configured in macOS, through EventKit.
actor SystemCalendarSource: CalendarSource {
    private let store = EKEventStore()

    enum AccessError: Error {
        case denied
    }

    /// Asks for access the first time; afterwards reports the user's decision.
    func ensureAccess() async throws {
        switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess:
            return
        case .notDetermined:
            guard try await store.requestFullAccessToEvents() else { throw AccessError.denied }
        default:
            throw AccessError.denied
        }
    }

    func calendars() async throws -> [CalendarInfo] {
        try await ensureAccess()
        return store.calendars(for: .event).map { calendar in
            CalendarInfo(
                id: calendar.calendarIdentifier,
                title: calendar.title,
                account: calendar.source?.title ?? "",
                colorHex: HexColor.hex(calendar.color),
                provider: .system
            )
        }
    }

    func events(in interval: DateInterval) async throws -> [CalendarEvent] {
        try await ensureAccess()
        let predicate = store.predicateForEvents(withStart: interval.start, end: interval.end, calendars: nil)
        return store.events(matching: predicate).map { event in
            CalendarEvent(
                id: event.calendarItemIdentifier,
                title: event.title ?? "",
                start: event.startDate,
                end: event.endDate,
                isAllDay: event.isAllDay,
                calendarID: event.calendar?.calendarIdentifier ?? "",
                provider: .system,
                webURL: nil,
                isRecurring: event.hasRecurrenceRules
            )
        }
    }
}

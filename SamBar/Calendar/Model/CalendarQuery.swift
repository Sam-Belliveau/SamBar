import Foundation

/// A frozen copy of `CalendarSettings` for the background calendar service.
struct CalendarQuery: Sendable, Equatable {
    var isEnabled = true
    var usesSystemCalendars = true
    var usesGoogleCalendar = false
    var googleClientID = ""
    var hiddenCalendarIDs: Set<String> = []
    var lookaheadDays = 7
    var maxEvents = 8
    var includesAllDayEvents = false
    var refreshMinutes = 1.0

    func interval(from now: Date) -> DateInterval {
        DateInterval(start: now, duration: TimeInterval(max(lookaheadDays, 1)) * 86_400)
    }
}

extension CalendarQuery {
    @MainActor
    init(_ settings: CalendarSettings) {
        isEnabled = settings.isEnabled
        usesSystemCalendars = settings.usesSystemCalendars
        usesGoogleCalendar = settings.usesGoogleCalendar
        googleClientID = settings.googleClientID.trimmingCharacters(in: .whitespaces)
        hiddenCalendarIDs = Set(settings.hiddenCalendarIDs)
        lookaheadDays = settings.lookaheadDays
        maxEvents = settings.maxEvents
        includesAllDayEvents = settings.includesAllDayEvents
        refreshMinutes = settings.refreshMinutes
    }
}

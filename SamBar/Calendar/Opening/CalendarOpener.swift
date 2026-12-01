import AppKit
import OSLog

/// Opens an event (or the calendar) where the user chose in settings.
@MainActor
enum CalendarOpener {
    static func open(_ event: CalendarEvent, action: CalendarClickAction) {
        let url: URL? = switch (action, event.provider) {
        case (.calendarApp, .system):
            calendarAppURL(for: event)
        case (_, .google):
            event.webURL ?? googleDayURL(event.start)
        case (.googleCalendarWeb, .system):
            googleDayURL(event.start)
        }
        guard let url else {
            Logger.calendar.error("No URL to open event \(event.id, privacy: .private)")
            return
        }
        let opened = NSWorkspace.shared.open(url)
        Logger.calendar.info("Open event \(url.absoluteString, privacy: .public): \(opened)")
    }

    /// Calendar's link to an event. A repeating event's identifier names the
    /// whole series, which Calendar opens at its first occurrence, so the link
    /// also names this occurrence by its start, in UTC.
    nonisolated static func calendarAppURL(for event: CalendarEvent) -> URL? {
        let occurrence = event.isRecurring
            ? event.start.formatted(Self.occurrenceFormat) + "/"
            : ""
        return URL(string: "ical://ekevent/\(occurrence)\(event.id)?method=show&options=more")
    }

    /// `20261201T182500Z`
    nonisolated private static let occurrenceFormat = Date.VerbatimFormatStyle(
        format: """
        \(year: .defaultDigits)\(month: .twoDigits)\(day: .twoDigits)T\
        \(hour: .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased))\
        \(minute: .twoDigits)\(second: .twoDigits)Z
        """,
        timeZone: .gmt,
        calendar: Calendar(identifier: .gregorian)
    )

    static func openCalendar(action: CalendarClickAction) {
        switch action {
        case .calendarApp:
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.iCal") {
                NSWorkspace.shared.openApplication(at: url, configuration: .init())
            }
        case .googleCalendarWeb:
            if let url = googleDayURL(.now) { NSWorkspace.shared.open(url) }
        }
    }

    private static func googleDayURL(_ date: Date) -> URL? {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let path = [parts.year, parts.month, parts.day].compactMap { $0.map(String.init) }.joined(separator: "/")
        return URL(string: "https://calendar.google.com/calendar/r/day/\(path)")
    }
}

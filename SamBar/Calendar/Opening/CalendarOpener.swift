import AppKit

/// Opens an event (or the calendar) where the user chose in settings.
@MainActor
enum CalendarOpener {
    static func open(_ event: CalendarEvent, action: CalendarClickAction) {
        let url: URL? = switch (action, event.provider) {
        case (.calendarApp, .system):
            URL(string: "ical://ekevent/\(event.id)?method=show&options=more")
        case (_, .google):
            event.webURL ?? googleDayURL(event.start)
        case (.googleCalendarWeb, .system):
            googleDayURL(event.start)
        }
        if let url { NSWorkspace.shared.open(url) }
    }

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

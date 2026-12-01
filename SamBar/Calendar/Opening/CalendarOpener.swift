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
        openInFront(url)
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
                NSWorkspace.shared.openApplication(at: url, configuration: frontConfiguration) { app, error in
                    bringForward(app?.processIdentifier, opening: url, error: error)
                }
            }
        case .googleCalendarWeb:
            if let url = googleDayURL(.now) { openInFront(url) }
        }
    }

    /// The bar's panel never makes SamBar the active app, and macOS lets only
    /// the active app bring another one forward, so an opened app would show
    /// the event behind whatever is in front. Once it has opened, it is brought
    /// forward through Accessibility instead, as when clicking an app's icon.
    private static func openInFront(_ url: URL) {
        NSWorkspace.shared.open(url, configuration: frontConfiguration) { app, error in
            bringForward(app?.processIdentifier, opening: url, error: error)
        }
    }

    private static var frontConfiguration: NSWorkspace.OpenConfiguration {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = true
        return configuration
    }

    nonisolated private static func bringForward(_ pid: pid_t?, opening url: URL, error: (any Error)?) {
        if let error {
            Logger.calendar.error("Couldn't open \(url.absoluteString, privacy: .public): \(error)")
            return
        }
        Logger.calendar.notice("Opened \(url.absoluteString, privacy: .public)")
        guard let pid else { return }
        Task { @MainActor in WindowFocuser.focus(pid: pid, windowID: nil) }
    }

    private static func googleDayURL(_ date: Date) -> URL? {
        let parts = Calendar.current.dateComponents([.year, .month, .day], from: date)
        let path = [parts.year, parts.month, parts.day].compactMap { $0.map(String.init) }.joined(separator: "/")
        return URL(string: "https://calendar.google.com/calendar/r/day/\(path)")
    }
}

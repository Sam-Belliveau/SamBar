import Foundation

/// Writes the time part of an event pill: "In 48m", "1h 5m Left", "1:25 PM",
/// "Wed 7:30 AM". Pure and clock-injected, so every case is unit-testable.
struct EventTimeFormatter: Sendable {
    var style = EventTimeStyle.relative
    /// Events starting sooner than this read "In 12m" instead of a clock time.
    var relativeWindow: TimeInterval = 3600
    var uses24HourClock = false
    var calendar = Calendar.current

    func label(for event: CalendarEvent, now: Date) -> String {
        if event.isAllDay {
            return calendar.isDate(event.start, inSameDayAs: now) ? "Today" : weekday(event.start)
        }
        if event.isInProgress(at: now) {
            return style == .relative ? remaining(until: event.end, now: now) : "Now"
        }
        let untilStart = event.start.timeIntervalSince(now)
        if style == .relative, untilStart < relativeWindow {
            return untilStart < 60 ? "Now" : "In " + Self.compactDuration(untilStart)
        }
        let time = clock(event.start)
        return calendar.isDate(event.start, inSameDayAs: now) ? time : "\(weekday(event.start)) \(time)"
    }

    /// Happening now, or starting within `window`.
    static func isImminent(_ event: CalendarEvent, now: Date, window: TimeInterval) -> Bool {
        event.isInProgress(at: now) || (event.start > now && event.start.timeIntervalSince(now) < window)
    }

    /// `1h 5m`, `2h`, `45m`. Rounds down, like a countdown.
    static func compactDuration(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds / 60)
        let hours = minutes / 60
        let rest = minutes % 60
        if hours == 0 { return "\(rest)m" }
        return rest == 0 ? "\(hours)h" : "\(hours)h \(rest)m"
    }

    private func remaining(until end: Date, now: Date) -> String {
        let left = end.timeIntervalSince(now)
        return left < 60 ? "Ending Soon" : Self.compactDuration(left) + " Left"
    }

    private func clock(_ date: Date) -> String {
        let hour: Date.FormatStyle.Symbol.VerbatimHour = uses24HourClock
            ? .twoDigits(clock: .twentyFourHour, hourCycle: .zeroBased)
            : .defaultDigits(clock: .twelveHour, hourCycle: .oneBased)
        let time = date.formatted(verbatim("\(hour: hour):\(minute: .twoDigits)"))
        guard !uses24HourClock else { return time }
        return time + " " + date.formatted(verbatim("\(dayPeriod: .standard(.abbreviated))"))
    }

    private func weekday(_ date: Date) -> String {
        date.formatted(verbatim("\(weekday: .abbreviated)"))
    }

    private func verbatim(_ pattern: Date.FormatString) -> Date.VerbatimFormatStyle {
        Date.VerbatimFormatStyle(
            format: pattern,
            locale: Locale(identifier: "en_US_POSIX"),
            timeZone: calendar.timeZone,
            calendar: calendar
        )
    }
}

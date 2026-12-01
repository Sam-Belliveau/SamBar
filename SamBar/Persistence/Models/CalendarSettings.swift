import Foundation
import SwiftData

/// Which events the calendar half of the bar shows. How they look lives in `StyleSettings`.
@Model
final class CalendarSettings: SingletonModel {
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    // MARK: Sources

    var isEnabled = true
    var usesSystemCalendars = true
    var usesGoogleCalendar = false
    /// OAuth client ID ("…apps.googleusercontent.com") of type iOS from Google Cloud.
    var googleClientID = ""
    var hiddenCalendarIDs: [String] = []

    // MARK: Which events

    var lookaheadDays = 7
    var maxEvents = 8
    var includesAllDayEvents = false

    // MARK: Time formatting

    var timeStyleRaw = EventTimeStyle.relative.rawValue
    /// Events closer than this show "In 12m" rather than a clock time.
    var relativeWindowMinutes = 60
    var clockFormatRaw = ClockFormat.system.rawValue
    /// Events starting within this many minutes are highlighted.
    var highlightMinutes = 60

    // MARK: Behaviour

    var clickActionRaw = CalendarClickAction.calendarApp.rawValue
    var refreshMinutes = 1.0

    init() {}
}

/// Typed access to options stored as raw strings. Persisting the raw value
/// (instead of the enum) lets schema migrations add options safely: a missing
/// or unrecognised value reads as the default rather than failing to decode.
extension CalendarSettings {
    var clockFormat: ClockFormat {
        get { ClockFormat(rawValue: clockFormatRaw) ?? .system }
        set { clockFormatRaw = newValue.rawValue }
    }

    var timeStyle: EventTimeStyle {
        get { EventTimeStyle(rawValue: timeStyleRaw) ?? .relative }
        set { timeStyleRaw = newValue.rawValue }
    }
    var clickAction: CalendarClickAction {
        get { CalendarClickAction(rawValue: clickActionRaw) ?? .calendarApp }
        set { clickActionRaw = newValue.rawValue }
    }
}

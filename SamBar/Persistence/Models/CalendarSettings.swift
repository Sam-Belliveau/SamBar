import Foundation
import SwiftData

/// Which events the calendar half of the bar shows, and how.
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

    // MARK: Text

    var fontFamily = ""
    var fontSize = 14.0
    var titleWeight = FontWeight.regular
    var timeWeight = FontWeight.bold
    /// Titles wider than this scroll (or truncate when the marquee is off).
    var maxTitleWidth = 150.0

    // MARK: Marquee

    var marqueeMode = MarqueeMode.always
    /// Points per second.
    var marqueeSpeed = 30.0
    /// Seconds the title rests between scrolls.
    var marqueePause = 3.0

    // MARK: Time formatting

    var timeStyle = EventTimeStyle.relative
    /// Events closer than this show "In 12m" rather than a clock time.
    var relativeWindowMinutes = 60
    var uses24HourClock = false
    /// Events starting within this many minutes are highlighted.
    var highlightMinutes = 60

    // MARK: Behaviour

    var clickAction = CalendarClickAction.calendarApp
    var refreshMinutes = 1.0

    init() {}
}

extension CalendarSettings {
    var titleFont: FontSpec {
        FontSpec(family: fontFamily, size: fontSize, weight: titleWeight)
    }

    var timeFont: FontSpec {
        FontSpec(family: fontFamily, size: fontSize, weight: timeWeight)
    }
}

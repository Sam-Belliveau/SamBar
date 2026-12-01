import CoreGraphics
import Foundation
@testable import SamBar

/// Small builders that keep test bodies about behaviour, not setup.
enum Fixtures {
    static let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    /// 2026-12-01 (a Tuesday) at `hour:minute` UTC.
    static func date(hour: Int, minute: Int = 0, dayOffset: Int = 0) -> Date {
        let components = DateComponents(year: 2026, month: 12, day: 1 + dayOffset, hour: hour, minute: minute)
        return utc.date(from: components) ?? .distantPast
    }

    static func event(
        _ title: String = "Meeting",
        start: Date,
        minutes: Double = 60,
        allDay: Bool = false,
        calendarID: String = "work"
    ) -> CalendarEvent {
        CalendarEvent(
            id: UUID().uuidString,
            title: title,
            start: start,
            end: start.addingTimeInterval(minutes * 60),
            isAllDay: allDay,
            calendarID: calendarID,
            provider: .system,
            webURL: nil
        )
    }

    static func app(_ pid: pid_t, _ bundleID: String, _ name: String) -> RunningApp {
        RunningApp(pid: pid, bundleID: bundleID, name: name, bundleURL: nil)
    }

    static func window(_ id: CGWindowID, pid: pid_t) -> WindowRecord {
        WindowRecord(id: id, ownerPID: pid, bounds: CGRect(x: 0, y: 0, width: 800, height: 600))
    }
}

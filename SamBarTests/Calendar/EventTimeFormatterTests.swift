import Foundation
import Testing
@testable import SamBar

@Suite("Event time labels")
struct EventTimeFormatterTests {
    private let formatter = EventTimeFormatter(calendar: Fixtures.utc)
    private let now = Fixtures.date(hour: 13)

    @Test("Starting soon reads as a countdown")
    func countdown() {
        let event = Fixtures.event(start: now.addingTimeInterval(48 * 60))
        #expect(formatter.label(for: event, now: now) == "In 48m")
    }

    @Test("Under a minute away reads Now")
    func underAMinute() {
        #expect(formatter.label(for: Fixtures.event(start: now.addingTimeInterval(30)), now: now) == "Now")
    }

    @Test("In progress shows time left")
    func inProgress() {
        let event = Fixtures.event(start: now.addingTimeInterval(-600), minutes: 75)
        #expect(formatter.label(for: event, now: now) == "1h 5m Left")
    }

    @Test("Last minute reads Ending Soon")
    func endingSoon() {
        let event = Fixtures.event(start: now.addingTimeInterval(-3570), minutes: 60)
        #expect(formatter.label(for: event, now: now) == "Ending Soon")
    }

    @Test("Later today shows the clock time")
    func laterToday() {
        let event = Fixtures.event(start: Fixtures.date(hour: 16, minute: 30))
        #expect(formatter.label(for: event, now: now) == "4:30 PM")
    }

    @Test("Another day adds the weekday")
    func anotherDay() {
        let event = Fixtures.event(start: Fixtures.date(hour: 7, minute: 30, dayOffset: 1))
        #expect(formatter.label(for: event, now: now) == "Wed 7:30 AM")
    }

    @Test func twentyFourHour() {
        var formatter = formatter
        formatter.uses24HourClock = true
        let event = Fixtures.event(start: Fixtures.date(hour: 16, minute: 5))
        #expect(formatter.label(for: event, now: now) == "16:05")
    }

    @Test("Clock style never counts down")
    func clockStyle() {
        var formatter = formatter
        formatter.style = .clock
        let event = Fixtures.event(start: now.addingTimeInterval(10 * 60))
        #expect(formatter.label(for: event, now: now) == "1:10 PM")
    }

    @Test(arguments: [(59.0 * 60, "59m"), (3600, "1h"), (3900, "1h 5m")])
    func compactDuration(seconds: Double, expected: String) {
        #expect(EventTimeFormatter.compactDuration(seconds) == expected)
    }

    @Test func imminence() {
        let soon = Fixtures.event(start: now.addingTimeInterval(30 * 60))
        let later = Fixtures.event(start: now.addingTimeInterval(3 * 3600))
        #expect(EventTimeFormatter.isImminent(soon, now: now, window: 3600))
        #expect(!EventTimeFormatter.isImminent(later, now: now, window: 3600))
    }
}

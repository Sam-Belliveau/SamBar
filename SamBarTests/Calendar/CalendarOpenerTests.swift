import Foundation
import Testing
@testable import SamBar

@Suite("Opening events in Calendar")
struct CalendarOpenerTests {
    private let start = Date(timeIntervalSince1970: 1_796_149_500) // 2026-12-01 18:25:00 UTC

    @Test("A single event links by its identifier")
    func single() {
        let event = Fixtures.event(start: start)
        let url = CalendarOpener.calendarAppURL(for: event)
        #expect(url?.absoluteString == "ical://ekevent/\(event.id)?method=show&options=more")
    }

    @Test("A repeating event links to this occurrence by its UTC start")
    func recurring() {
        var event = Fixtures.event(start: start)
        event.isRecurring = true
        let url = CalendarOpener.calendarAppURL(for: event)
        #expect(url?.absoluteString == "ical://ekevent/20261201T182500Z/\(event.id)?method=show&options=more")
    }
}

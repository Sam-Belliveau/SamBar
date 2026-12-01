import Foundation
import Testing
@testable import SamBar

@Suite("Google Calendar parsing")
struct GoogleEventMappingTests {
    private func decode(_ json: String) throws -> GoogleEventDTO {
        try JSONDecoder().decode(GoogleEventDTO.self, from: Data(json.utf8))
    }

    @Test func timedEvent() throws {
        let dto = try decode("""
        {"id":"1","summary":"Standup","htmlLink":"https://calendar.google.com/e",
         "start":{"dateTime":"2026-12-01T09:00:00-05:00"},"end":{"dateTime":"2026-12-01T09:15:00-05:00"}}
        """)
        let event = try #require(GoogleEventMapping.event(from: dto, calendarID: "primary"))
        #expect(event.title == "Standup")
        #expect(!event.isAllDay)
        #expect(event.end.timeIntervalSince(event.start) == 900)
        #expect(event.webURL?.host() == "calendar.google.com")
    }

    @Test func allDayEvent() throws {
        let dto = try decode(#"{"id":"2","start":{"date":"2026-12-02"},"end":{"date":"2026-12-03"}}"#)
        let event = try #require(GoogleEventMapping.event(from: dto, calendarID: "primary"))
        #expect(event.isAllDay)
        #expect(event.title == "(No title)")
    }

    @Test("Declined and cancelled events are dropped")
    func declined() throws {
        let declined = try decode("""
        {"id":"3","start":{"dateTime":"2026-12-01T09:00:00Z"},"end":{"dateTime":"2026-12-01T10:00:00Z"},
         "attendees":[{"self":true,"responseStatus":"declined"}]}
        """)
        let cancelled = try decode("""
        {"id":"4","status":"cancelled",
         "start":{"dateTime":"2026-12-01T09:00:00Z"},"end":{"dateTime":"2026-12-01T10:00:00Z"}}
        """)
        #expect(GoogleEventMapping.event(from: declined, calendarID: "p") == nil)
        #expect(GoogleEventMapping.event(from: cancelled, calendarID: "p") == nil)
    }
}

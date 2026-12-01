import Foundation
import Testing
@testable import SamBar

@Suite("Merging calendar sources")
struct CalendarFeedAssemblerTests {
    private let now = Fixtures.date(hour: 9)

    @Test("Sorts, drops ended, all-day, hidden and duplicate events, and caps the count")
    func assemble() {
        let first = Fixtures.event("First", start: now.addingTimeInterval(600))
        let duplicate = Fixtures.event("First", start: now.addingTimeInterval(600), calendarID: "google")
        let parts = [
            CalendarFeedAssembler.Part(events: [
                Fixtures.event("Second", start: now.addingTimeInterval(3600)),
                first,
                Fixtures.event("Ended", start: now.addingTimeInterval(-7200)),
                Fixtures.event("Holiday", start: now, allDay: true),
                Fixtures.event("Hidden", start: now.addingTimeInterval(60), calendarID: "secret"),
                Fixtures.event("Third", start: now.addingTimeInterval(7200)),
            ]),
            CalendarFeedAssembler.Part(events: [duplicate], problem: .googleSignedOut),
        ]
        var query = CalendarQuery()
        query.hiddenCalendarIDs = ["secret"]
        query.maxEvents = 2
        let feed = CalendarFeedAssembler.assemble(parts, query: query, now: now)
        #expect(feed.events.map(\.title) == ["First", "Second"])
        #expect(feed.problems == [.googleSignedOut])
    }
}

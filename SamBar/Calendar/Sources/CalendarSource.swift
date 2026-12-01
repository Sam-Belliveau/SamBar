import Foundation

/// A place events come from. Each source is an actor, so fetches run off the
/// main thread and sources never block each other.
protocol CalendarSource: Actor {
    func calendars() async throws -> [CalendarInfo]
    func events(in interval: DateInterval) async throws -> [CalendarEvent]
}

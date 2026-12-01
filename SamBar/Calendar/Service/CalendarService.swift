import Foundation
import OSLog

/// Fetches events from every enabled source in the background, on a timer and
/// on demand, and publishes a `CalendarFeed` whenever the result changes.
actor CalendarService {
    nonisolated let feeds: AsyncStream<CalendarFeed>
    private let continuation: AsyncStream<CalendarFeed>.Continuation

    private let system = SystemCalendarSource()
    private let google = GoogleCalendarSource()
    private var query: CalendarQuery?
    private var latest: CalendarFeed?
    private var timer: Task<Void, Never>?

    init() {
        (feeds, continuation) = AsyncStream.makeStream(bufferingPolicy: .bufferingNewest(1))
    }

    func update(_ query: CalendarQuery) async {
        guard query != self.query else { return }
        self.query = query
        await google.setClientID(query.googleClientID)
        restartTimer(every: query.refreshMinutes)
        await refresh()
    }

    func refresh() async {
        guard let query else { return }
        guard query.isEnabled else {
            publish(.empty)
            return
        }
        let interval = query.interval(from: .now)
        async let systemPart = fetch(from: system, enabled: query.usesSystemCalendars, in: interval)
        async let googlePart = fetch(from: google, enabled: query.usesGoogleCalendar, in: interval)
        let parts = await [systemPart, googlePart]
        publish(CalendarFeedAssembler.assemble(parts, query: query))
    }

    private func fetch(
        from source: any CalendarSource,
        enabled: Bool,
        in interval: DateInterval
    ) async -> CalendarFeedAssembler.Part {
        guard enabled else { return .init() }
        do {
            async let calendars = source.calendars()
            async let events = source.events(in: interval)
            return try await .init(events: events, calendars: calendars)
        } catch {
            Logger.calendar.error("Calendar fetch failed: \(error)")
            return .init(problem: Self.problem(for: error))
        }
    }

    private func publish(_ feed: CalendarFeed) {
        guard feed != latest else { return }
        latest = feed
        continuation.yield(feed)
    }

    private func restartTimer(every minutes: Double) {
        timer?.cancel()
        let period = Duration.seconds(max(minutes, 0.25) * 60)
        timer = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: period, tolerance: period / 10)
                await self?.refresh()
            }
        }
    }

    private static func problem(for error: any Error) -> CalendarProblem {
        switch error {
        case SystemCalendarSource.AccessError.denied: .systemAccessDenied
        case GoogleCalendarSource.SourceError.notConfigured: .googleNotConfigured
        case GoogleCalendarSource.SourceError.signedOut: .googleSignedOut
        default: .googleFailed(error.localizedDescription)
        }
    }
}

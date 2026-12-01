import Foundation

/// Events straight from the Google Calendar API, for the signed-in account.
actor GoogleCalendarSource: CalendarSource {
    enum SourceError: Error {
        case notConfigured
        case signedOut
    }

    private var clientID = ""

    func setClientID(_ clientID: String) {
        self.clientID = clientID
    }

    func calendars() async throws -> [CalendarInfo] {
        let api = try await authorizedAPI()
        return try await api.calendarList().map { calendar in
            CalendarInfo(
                id: calendar.id,
                title: calendar.summary ?? calendar.id,
                account: "Google",
                colorHex: (calendar.backgroundColor ?? "#888888") + "FF",
                provider: .google
            )
        }
    }

    func events(in interval: DateInterval) async throws -> [CalendarEvent] {
        let api = try await authorizedAPI()
        let calendars = try await api.calendarList().filter { $0.selected ?? true }
        return try await withThrowingTaskGroup(of: [CalendarEvent].self) { group in
            for calendar in calendars {
                group.addTask {
                    try await api.events(calendarID: calendar.id, in: interval).compactMap { dto in
                        GoogleEventMapping.event(from: dto, calendarID: calendar.id)
                    }
                }
            }
            return try await group.reduce(into: []) { $0 += $1 }
        }
    }

    /// An API client with a fresh access token, refreshing and re-saving it if needed.
    private func authorizedAPI() async throws -> GoogleCalendarAPI {
        guard !clientID.isEmpty else { throw SourceError.notConfigured }
        guard var credentials = GoogleCredentialStore.load() else { throw SourceError.signedOut }
        if credentials.needsRefresh() {
            credentials = try await GoogleOAuthClient(clientID: clientID).refreshed(credentials)
            try GoogleCredentialStore.save(credentials)
        }
        return GoogleCalendarAPI(accessToken: credentials.accessToken)
    }
}

/// Converts Google's event JSON into a `CalendarEvent`.
enum GoogleEventMapping {
    static func event(from dto: GoogleEventDTO, calendarID: String) -> CalendarEvent? {
        guard !dto.isCancelledOrDeclined, let start = date(dto.start), let end = date(dto.end) else { return nil }
        return CalendarEvent(
            id: "google:\(dto.id)",
            title: dto.summary ?? "(No title)",
            start: start,
            end: end,
            isAllDay: dto.start.dateTime == nil,
            calendarID: calendarID,
            provider: .google,
            webURL: dto.htmlLink.flatMap(URL.init(string:))
        )
    }

    /// Timed events carry an RFC 3339 `dateTime`; all-day events a local `date`.
    static func date(_ moment: GoogleEventDTO.Moment) -> Date? {
        if let dateTime = moment.dateTime {
            return try? Date(dateTime, strategy: .iso8601)
        }
        if let day = moment.date {
            let format = Date.ISO8601FormatStyle(timeZone: .current).year().month().day()
            return try? Date(day, strategy: format)
        }
        return nil
    }
}

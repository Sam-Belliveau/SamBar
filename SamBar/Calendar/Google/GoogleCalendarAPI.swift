import Foundation

/// The two Google Calendar v3 endpoints SamBar reads.
struct GoogleCalendarAPI: Sendable {
    enum APIError: LocalizedError {
        case http(Int)

        var errorDescription: String? {
            switch self {
            case let .http(code): "HTTP \(code)"
            }
        }
    }

    let accessToken: String

    func calendarList() async throws -> [GoogleCalendarDTO] {
        let response: GoogleListDTO<GoogleCalendarDTO> = try await get("users/me/calendarList", query: [:])
        return response.items ?? []
    }

    func events(calendarID: String, in interval: DateInterval) async throws -> [GoogleEventDTO] {
        let format = Date.ISO8601FormatStyle()
        let escapedID = calendarID.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? calendarID
        let path = "calendars/\(escapedID)/events"
        let response: GoogleListDTO<GoogleEventDTO> = try await get(path, query: [
            "timeMin": interval.start.formatted(format),
            "timeMax": interval.end.formatted(format),
            "singleEvents": "true",
            "orderBy": "startTime",
            "maxResults": "50",
        ])
        return response.items ?? []
    }

    private func get<Response: Decodable>(_ path: String, query: [String: String]) async throws -> Response {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.googleapis.com"
        components.percentEncodedPath = "/calendar/v3/" + path
        components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard let url = components.url else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else { throw APIError.http(status) }
        return try JSONDecoder().decode(Response.self, from: data)
    }
}

// MARK: - Wire formats

struct GoogleListDTO<Item: Decodable>: Decodable {
    let items: [Item]?
}

struct GoogleCalendarDTO: Decodable {
    let id: String
    let summary: String?
    let backgroundColor: String?
    let selected: Bool?
}

struct GoogleEventDTO: Decodable {
    struct Moment: Decodable {
        let dateTime: String?
        let date: String?
    }

    struct Attendee: Decodable {
        let isSelf: Bool?
        let responseStatus: String?

        enum CodingKeys: String, CodingKey {
            case isSelf = "self"
            case responseStatus
        }
    }

    let id: String
    let status: String?
    let summary: String?
    let htmlLink: String?
    let start: Moment
    let end: Moment
    let attendees: [Attendee]?

    var isCancelledOrDeclined: Bool {
        status == "cancelled" || attendees?.contains { $0.isSelf == true && $0.responseStatus == "declined" } == true
    }
}

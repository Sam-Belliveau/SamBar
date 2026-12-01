import CryptoKit
import Foundation

/// Google's OAuth 2.0 flow for installed apps, using PKCE instead of a client secret.
///
/// Requires a Google Cloud OAuth client of type **iOS** (which also serves macOS):
/// its reversed client ID is the redirect URL scheme, so no local web server or
/// stored secret is needed.
struct GoogleOAuthClient: Sendable {
    enum OAuthError: LocalizedError {
        case invalidClientID
        case missingCode
        case server(String)

        var errorDescription: String? {
            switch self {
            case .invalidClientID: "The client ID should end in .apps.googleusercontent.com"
            case .missingCode: "Google did not return an authorization code"
            case let .server(message): message
            }
        }
    }

    static let scopes = ["openid", "email", "https://www.googleapis.com/auth/calendar.readonly"]
    private static let tokenURL = URL(string: "https://oauth2.googleapis.com/token")

    let clientID: String

    init(clientID: String) throws {
        let suffix = ".apps.googleusercontent.com"
        guard clientID.hasSuffix(suffix), clientID.count > suffix.count else { throw OAuthError.invalidClientID }
        self.clientID = clientID
    }

    /// `com.googleusercontent.apps.<id>` — the scheme Google redirects back to.
    var callbackScheme: String {
        clientID.split(separator: ".").reversed().joined(separator: ".")
    }

    var redirectURI: String { "\(callbackScheme):/oauth2redirect" }

    func authorizationURL(challenge: String, state: String) -> URL? {
        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")
        components?.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: Self.scopes.joined(separator: " ")),
            URLQueryItem(name: "code_challenge", value: challenge),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "access_type", value: "offline"),
            URLQueryItem(name: "prompt", value: "consent"),
        ]
        return components?.url
    }

    func exchange(code: String, verifier: String) async throws -> GoogleCredentials {
        let response = try await postToken([
            "grant_type": "authorization_code",
            "code": code,
            "code_verifier": verifier,
            "client_id": clientID,
            "redirect_uri": redirectURI,
        ])
        guard let refreshToken = response.refreshToken else {
            throw OAuthError.server("Google did not grant offline access")
        }
        return GoogleCredentials(
            refreshToken: refreshToken,
            accessToken: response.accessToken,
            expiresAt: .now.addingTimeInterval(response.expiresIn),
            email: response.idToken.flatMap(IDTokenPayload.email)
        )
    }

    func refreshed(_ credentials: GoogleCredentials) async throws -> GoogleCredentials {
        let response = try await postToken([
            "grant_type": "refresh_token",
            "refresh_token": credentials.refreshToken,
            "client_id": clientID,
        ])
        var updated = credentials
        updated.accessToken = response.accessToken
        updated.expiresAt = .now.addingTimeInterval(response.expiresIn)
        return updated
    }

    private func postToken(_ form: [String: String]) async throws -> TokenResponse {
        guard let url = Self.tokenURL else { throw OAuthError.server("Bad token URL") }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = FormEncoding.encode(form)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            let failure = try? JSONDecoder().decode(TokenFailure.self, from: data)
            throw OAuthError.server(failure?.errorDescription ?? failure?.error ?? "Token request failed")
        }
        return try JSONDecoder().decode(TokenResponse.self, from: data)
    }
}

/// Wire formats of Google's token endpoint.
private struct TokenResponse: Decodable {
    let accessToken: String
    let expiresIn: TimeInterval
    let refreshToken: String?
    let idToken: String?

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case expiresIn = "expires_in"
        case refreshToken = "refresh_token"
        case idToken = "id_token"
    }
}

private struct TokenFailure: Decodable {
    let error: String
    let errorDescription: String?

    enum CodingKeys: String, CodingKey {
        case error
        case errorDescription = "error_description"
    }
}

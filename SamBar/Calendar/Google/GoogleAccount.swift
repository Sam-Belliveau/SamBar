import Foundation
import Observation
import OSLog

/// The signed-in Google account, as shown in settings.
@MainActor
@Observable
final class GoogleAccount {
    private(set) var email: String?
    private(set) var isSignedIn: Bool
    private(set) var isSigningIn = false
    private(set) var lastError: String?

    /// Called after sign-in or sign-out so the calendar can refresh.
    @ObservationIgnored var onChange: @MainActor () -> Void = {}

    init() {
        let stored = GoogleCredentialStore.load()
        email = stored?.email
        isSignedIn = stored != nil
    }

    func signIn(clientID: String) async {
        isSigningIn = true
        lastError = nil
        defer { isSigningIn = false }
        do {
            let credentials = try await Self.authorize(clientID: clientID)
            try GoogleCredentialStore.save(credentials)
            email = credentials.email
            isSignedIn = true
            onChange()
        } catch {
            Logger.calendar.error("Google sign-in failed: \(error)")
            lastError = error.localizedDescription
        }
    }

    func signOut() {
        GoogleCredentialStore.delete()
        email = nil
        isSignedIn = false
        onChange()
    }

    private static func authorize(clientID: String) async throws -> GoogleCredentials {
        let client = try GoogleOAuthClient(clientID: clientID.trimmingCharacters(in: .whitespaces))
        let pkce = PKCE()
        let state = UUID().uuidString
        guard let url = client.authorizationURL(challenge: pkce.challenge, state: state) else {
            throw GoogleOAuthClient.OAuthError.invalidClientID
        }
        let callback = try await GoogleSignInSession().authorize(url: url, callbackScheme: client.callbackScheme)
        let items = URLComponents(url: callback, resolvingAgainstBaseURL: false)?.queryItems ?? []
        guard
            items.first(where: { $0.name == "state" })?.value == state,
            let code = items.first(where: { $0.name == "code" })?.value
        else { throw GoogleOAuthClient.OAuthError.missingCode }
        return try await client.exchange(code: code, verifier: pkce.verifier)
    }
}

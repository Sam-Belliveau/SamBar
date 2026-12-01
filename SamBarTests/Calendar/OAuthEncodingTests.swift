import Foundation
import Testing
@testable import SamBar

@Suite("OAuth helpers")
struct OAuthEncodingTests {
    @Test("The callback scheme is the reversed client ID")
    func callbackScheme() throws {
        let client = try GoogleOAuthClient(clientID: "123-abc.apps.googleusercontent.com")
        #expect(client.callbackScheme == "com.googleusercontent.apps.123-abc")
        #expect(client.redirectURI == "com.googleusercontent.apps.123-abc:/oauth2redirect")
    }

    @Test func rejectsWrongClientType() {
        #expect(throws: GoogleOAuthClient.OAuthError.self) {
            _ = try GoogleOAuthClient(clientID: "not-a-client")
        }
    }

    @Test("PKCE verifier and challenge are URL-safe")
    func pkce() {
        let pkce = PKCE()
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_"))
        let isURLSafe = pkce.verifier.unicodeScalars.allSatisfy { allowed.contains($0) }
        #expect(isURLSafe)
        #expect(pkce.challenge.count == 43)
    }

    @Test func readsEmailFromIDToken() {
        let payload = Base64URL.encode(Data(#"{"email":"someone@example.com"}"#.utf8))
        #expect(IDTokenPayload.email("header.\(payload).signature") == "someone@example.com")
    }
}

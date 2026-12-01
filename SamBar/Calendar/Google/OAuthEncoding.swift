import CryptoKit
import Foundation

/// `application/x-www-form-urlencoded` bodies.
enum FormEncoding {
    static func encode(_ form: [String: String]) -> Data {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        let pairs = form.sorted { $0.key < $1.key }.map { key, value in
            let escaped = value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
            return "\(key)=\(escaped)"
        }
        return Data(pairs.joined(separator: "&").utf8)
    }
}

/// Proof Key for Code Exchange (RFC 7636): proves the app that finishes sign-in
/// is the one that started it, without a client secret.
struct PKCE: Sendable {
    let verifier: String
    let challenge: String

    init() {
        var generator = SystemRandomNumberGenerator()
        let bytes = (0..<48).map { _ in UInt8.random(in: .min ... .max, using: &generator) }
        verifier = Base64URL.encode(Data(bytes))
        challenge = Base64URL.encode(Data(SHA256.hash(data: Data(verifier.utf8))))
    }
}

enum Base64URL {
    static func encode(_ data: Data) -> String {
        data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    static func decode(_ text: String) -> Data? {
        var base64 = text.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        base64 += String(repeating: "=", count: (4 - base64.count % 4) % 4)
        return Data(base64Encoded: base64)
    }
}

/// Reads the signed-in email from an OpenID Connect ID token. Display only,
/// so the signature is not verified.
enum IDTokenPayload {
    private struct Claims: Decodable {
        let email: String?
    }

    static func email(_ token: String) -> String? {
        let parts = token.split(separator: ".")
        guard parts.count == 3, let data = Base64URL.decode(String(parts[1])) else { return nil }
        return (try? JSONDecoder().decode(Claims.self, from: data))?.email
    }
}

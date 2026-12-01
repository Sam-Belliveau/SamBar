import Foundation
import Security

/// Tokens from a Google sign-in. The refresh token is long-lived; the access
/// token is renewed from it whenever it is about to expire.
struct GoogleCredentials: Codable, Sendable, Equatable {
    var refreshToken: String
    var accessToken: String
    var expiresAt: Date
    var email: String?

    func needsRefresh(at now: Date = .now) -> Bool {
        expiresAt.timeIntervalSince(now) < 60
    }
}

/// Keeps Google credentials in the login Keychain, never in SwiftData or iCloud.
enum GoogleCredentialStore {
    private static let service = "com.samb.SamBar.google"
    private static let account = "default"

    static func load() -> GoogleCredentials? {
        var result: CFTypeRef?
        let status = unsafe SecItemCopyMatching(query(returningData: true) as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else { return nil }
        return try? JSONDecoder().decode(GoogleCredentials.self, from: data)
    }

    static func save(_ credentials: GoogleCredentials) throws {
        let data = try JSONEncoder().encode(credentials)
        let attributes = [kSecValueData as String: data] as CFDictionary
        let status = SecItemUpdate(query(returningData: false) as CFDictionary, attributes)
        if status == errSecItemNotFound {
            var item = query(returningData: false)
            item[kSecValueData as String] = data
            item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            try check(SecItemAdd(item as CFDictionary, nil))
        } else {
            try check(status)
        }
    }

    static func delete() {
        SecItemDelete(query(returningData: false) as CFDictionary)
    }

    private static func query(returningData: Bool) -> [String: Any] {
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
        if returningData {
            query[kSecReturnData as String] = true
            query[kSecMatchLimit as String] = kSecMatchLimitOne
        }
        return query
    }

    private static func check(_ status: OSStatus) throws {
        guard status == errSecSuccess else {
            throw NSError(domain: NSOSStatusErrorDomain, code: Int(status))
        }
    }
}

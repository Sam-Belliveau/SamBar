import Foundation

/// macOS's own "Options → Assign To → This Desktop" table, stored by the Dock in
/// `com.apple.spaces` as lowercased bundle ID → desktop UUID.
enum SpacesAppBindings {
    /// Binding value meaning "All Desktops".
    static let allDesktops = "AllSpaces"

    private static let domain = "com.apple.spaces"
    private static let key = "app-bindings"

    static func current() -> [String: String] {
        CFPreferencesAppSynchronize(domain as CFString)
        return CFPreferencesCopyAppValue(key as CFString, domain as CFString) as? [String: String] ?? [:]
    }

    /// Replaces the table. The Dock only reads it at launch; see `DockProcess.restart()`.
    static func replace(with bindings: [String: String]) {
        CFPreferencesSetAppValue(key as CFString, bindings as CFDictionary, domain as CFString)
        CFPreferencesAppSynchronize(domain as CFString)
    }
}

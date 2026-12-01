import Foundation

/// Whether settings sync through iCloud. Kept in UserDefaults rather than
/// SwiftData because it decides how the SwiftData store itself is opened.
enum ICloudPreference {
    private static let key = "syncsSettingsWithICloud"

    static var isEnabled: Bool {
        get { UserDefaults.standard.object(forKey: key) as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }

    /// iCloud needs a provisioned build; ad-hoc builds always store locally.
    static var isAvailable: Bool { ModelContainerFactory.canSyncWithICloud }
}

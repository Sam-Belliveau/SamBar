import Foundation
import Observation

/// The selected settings page, shared between the window controller (which can
/// open a specific page) and the sidebar. Remembered across launches, since
/// Apple's guidelines ask settings windows to reopen on the last pane viewed.
@MainActor
@Observable
final class SettingsNavigation {
    private static let key = "settingsPane"

    var selection: SettingsSection? {
        didSet { UserDefaults.standard.set(selection?.rawValue, forKey: Self.key) }
    }

    init() {
        let saved = UserDefaults.standard.string(forKey: Self.key).flatMap(SettingsSection.init(rawValue:))
        selection = saved ?? .application
    }
}

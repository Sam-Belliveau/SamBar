import Observation

/// The selected settings page, shared between the window controller (which can
/// open a specific page) and the sidebar.
@MainActor
@Observable
final class SettingsNavigation {
    var selection: SettingsSection? = .application
}

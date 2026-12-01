import SwiftUI

/// What the bar's views can ask the app to do. Injected through the environment
/// so views stay free of service references and previews can pass no-ops.
struct BarActions {
    var showDesktop: @MainActor (Desktop) -> Void = { _ in }
    var focusApp: @MainActor (DesktopApp, Desktop) -> Void = { _, _ in }
    var openEvent: @MainActor (CalendarEvent) -> Void = { _ in }
    var openCalendar: @MainActor () -> Void = {}
    var openSettings: @MainActor (SettingsSection?) -> Void = { _ in }
    /// Debug builds only: the material comparison window.
    var openMaterialLab: @MainActor () -> Void = {}
}

extension EnvironmentValues {
    @Entry var barActions = BarActions()
}

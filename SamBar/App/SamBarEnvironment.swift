import SwiftData
import SwiftUI

/// Puts every model a SamBar view may read into the environment.
///
/// The settings singletons are read through the store here, so if iCloud
/// replaces one, every view switches to the survivor automatically.
struct SamBarEnvironment: ViewModifier {
    let services: AppServices

    func body(content: Content) -> some View {
        let store = services.store
        content
            .environment(store)
            .environment(store.general)
            .environment(store.style)
            .environment(store.desktops)
            .environment(store.calendar)
            .environment(services.desktops)
            .environment(services.calendar)
            .environment(services.google)
            .environment(services.assignments)
            .environment(services.dragSwitcher)
            .environment(services.modifierKeys)
            .environment(services.loginItem)
            .environment(services.permissions)
            .environment(services.appCatalog)
            .environment(\.barActions, services.barActions)
            .modelContainer(store.container)
    }
}

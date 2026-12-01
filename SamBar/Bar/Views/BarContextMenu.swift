import AppKit
import SwiftUI

/// The app-wide part of the bar's right-click menu. Each item's own menu puts
/// actions for that item first (see `View.barContextMenu`), then these.
struct BarContextMenu: View {
    @Environment(LoginItem.self) private var loginItem
    @Environment(\.barActions) private var actions

    var body: some View {
        Toggle("Open at Login", isOn: Binding(get: { loginItem.isEnabled }, set: loginItem.setEnabled))
        Button("SamBar Settings…") { actions.openSettings(nil) }
        #if DEBUG
        Button("Material Lab…") { actions.openMaterialLab() }
        #endif
        Divider()
        Button("Quit SamBar") { NSApp.terminate(nil) }
    }
}

extension View {
    /// A right-click menu with `items` for the clicked thing, then the app-wide items.
    func barContextMenu(@ViewBuilder _ items: () -> some View) -> some View {
        let items = items()
        return contextMenu {
            items
            Divider()
            BarContextMenu()
        }
    }
}

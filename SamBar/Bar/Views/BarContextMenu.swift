import SwiftUI

/// Right-click menu on any pill.
struct BarContextMenu: View {
    @Environment(LoginItem.self) private var loginItem
    @Environment(\.barActions) private var actions

    var body: some View {
        Toggle("Open at Login", isOn: Binding(get: { loginItem.isEnabled }, set: loginItem.setEnabled))
        Button("More Bar Settings…") { actions.openSettings(nil) }
        #if DEBUG
        Button("Material Lab…") { actions.openMaterialLab() }
        #endif
        Divider()
        Button("Quit SamBar") { NSApp.terminate(nil) }
    }
}

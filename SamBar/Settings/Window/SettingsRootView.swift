import SwiftUI

/// Two-pane settings, laid out like System Settings.
struct SettingsRootView: View {
    @Environment(SettingsNavigation.self) private var navigation
    @Environment(PermissionsModel.self) private var permissions
    @Environment(AppCatalogModel.self) private var catalog

    var body: some View {
        @Bindable var navigation = navigation
        NavigationSplitView {
            List(SettingsSection.allCases, selection: $navigation.selection) { section in
                Label {
                    Text(section.title)
                } icon: {
                    SidebarIconTile(systemImage: section.systemImage, tint: section.tint)
                }
            }
            .navigationSplitViewColumnWidth(min: 190, ideal: 210, max: 260)
            .toolbar(removing: .sidebarToggle)
        } detail: {
            detail(navigation.selection ?? .application)
                // A fresh view per page, so collapsed groups reset when you come back.
                .id(navigation.selection)
                // The window's title names the visible pane.
                .navigationTitle((navigation.selection ?? .application).title)
        }
        .frame(minWidth: 720, minHeight: 480)
        .task { await permissions.monitorWhileVisible() }
        .task { await catalog.load() }
    }

    @ViewBuilder
    private func detail(_ section: SettingsSection) -> some View {
        switch section {
        case .application: ApplicationSettingsView()
        case .desktops: DesktopsSettingsView()
        case .calendar: CalendarSettingsView()
        case .style: StyleSettingsView()
        }
    }
}

/// A white symbol on a colored rounded square, like System Settings' sidebar.
private struct SidebarIconTile: View {
    let systemImage: String
    let tint: Color

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(.white)
            .frame(width: 24, height: 24)
            .background(tint.gradient, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .padding(.vertical, 2)
    }
}

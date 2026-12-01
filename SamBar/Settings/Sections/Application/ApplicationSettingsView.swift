import AppKit
import SwiftUI

/// Login item, permissions, sync, and window-manager integration.
struct ApplicationSettingsView: View {
    @Environment(LoginItem.self) private var loginItem
    @Environment(PermissionsModel.self) private var permissions
    @Environment(GeneralSettings.self) private var general
    @State private var syncsWithICloud = ICloudPreference.isEnabled && ICloudPreference.isAvailable

    var body: some View {
        @Bindable var general = general
        Form {
            Section {
                Toggle("Open at Login", isOn: Binding(get: { loginItem.isEnabled }, set: loginItem.setEnabled))
            }
            Section("Permissions") {
                PermissionRow(
                    title: "Accessibility",
                    explanation: "Switch desktops and focus windows when you click the bar.",
                    isGranted: permissions.hasAccessibility,
                    grant: AccessibilityPermission.openSystemSettings
                )
                PermissionRow(
                    title: "Calendars",
                    explanation: "Show upcoming events from the calendars set up on this Mac.",
                    isGranted: permissions.hasCalendarAccess,
                    grant: { Task { await permissions.requestCalendarAccess() } }
                )
            }
            Section {
                Toggle("Match window gaps to the bar", isOn: $general.managesRectangleGaps)
            } header: {
                Text("Rectangle")
            } footer: {
                Text(
                    "Rectangle and Rectangle Pro keep windows as far from the screen edges as the pills, as far "
                        + "apart as the pills, and above the bar. Set the spacing under Style → Padding."
                )
            }
            iCloudSection
            Section {
                DisclosureGroup("Advanced") {
                    SettingsSlider(
                        title: "Window scan interval",
                        value: $general.windowScanInterval,
                        range: 0.25...5,
                        step: 0.25,
                        unit: "s"
                    )
                }
            }
        }
    }

    private var iCloudSection: some View {
        Section {
            Toggle("Sync settings with iCloud", isOn: $syncsWithICloud)
                .disabled(!ICloudPreference.isAvailable)
                .onChange(of: syncsWithICloud) { ICloudPreference.isEnabled = syncsWithICloud }
            if syncsWithICloud != ModelContainerFactory.canSyncWithICloud && ICloudPreference.isAvailable {
                Button("Relaunch to Apply") { Relauncher.relaunch() }
            }
        } header: {
            Text("Sync")
        } footer: {
            if !ICloudPreference.isAvailable {
                Text("This build isn't provisioned for iCloud, so settings stay on this Mac.")
            }
        }
    }
}

/// Starts a fresh copy of SamBar and quits this one.
@MainActor
enum Relauncher {
    static func relaunch() {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: configuration) { _, _ in
            Task { @MainActor in NSApp.terminate(nil) }
        }
    }
}

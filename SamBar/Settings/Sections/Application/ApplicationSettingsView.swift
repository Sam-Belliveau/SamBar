import AppKit
import SwiftUI

/// Login item, permissions, integrations and sync.
struct ApplicationSettingsView: View {
    @Environment(LoginItem.self) private var loginItem
    @Environment(PermissionsModel.self) private var permissions
    @Environment(GeneralSettings.self) private var general

    var body: some View {
        @Bindable var general = general
        SettingsPage {
            SettingsGroup("General", systemImage: "gearshape") {
                Toggle(isOn: Binding(get: { loginItem.isEnabled }, set: loginItem.setEnabled)) {
                    Label("Open at Login", systemImage: "power")
                }
            }
            SettingsGroup("Permissions", systemImage: "lock.shield") {
                PermissionRow(
                    title: "Accessibility",
                    systemImage: "accessibility",
                    explanation: "Switch desktops and focus windows when you click the bar.",
                    isGranted: permissions.hasAccessibility,
                    grant: AccessibilityPermission.openSystemSettings
                )
                PermissionRow(
                    title: "Calendars",
                    systemImage: "calendar",
                    explanation: "Show upcoming events from the calendars set up on this Mac.",
                    isGranted: permissions.hasCalendarAccess,
                    grant: { Task { await permissions.requestCalendarAccess() } }
                )
                PermissionRow(
                    title: "Screen Recording",
                    systemImage: "rectangle.dashed.badge.record",
                    explanation: "Only for SamBar Glass, which refracts what is behind the bar.",
                    isGranted: permissions.hasScreenCapture,
                    grant: ScreenCapturePermission.request
                )
            }
            SettingsGroup("Window Manager", systemImage: "rectangle.split.2x1") {
                Toggle(isOn: $general.managesRectangleGaps) {
                    Label("Match Rectangle's gaps to the bar", systemImage: "rectangle.inset.filled")
                }
            }
            ICloudSyncGroup()
        }
    }
}

/// iCloud sync, which needs a relaunch to switch stores.
private struct ICloudSyncGroup: View {
    @State private var syncsWithICloud = ICloudPreference.isEnabled && ICloudPreference.isAvailable

    var body: some View {
        SettingsGroup(
            "Sync",
            systemImage: "icloud",
            footer: ICloudPreference.isAvailable
                ? nil
                : "This build isn't provisioned for iCloud, so settings stay on this Mac."
        ) {
            Toggle(isOn: $syncsWithICloud) {
                Label("Sync settings with iCloud", systemImage: "arrow.triangle.2.circlepath.icloud")
            }
            .disabled(!ICloudPreference.isAvailable)
            .onChange(of: syncsWithICloud) { ICloudPreference.isEnabled = syncsWithICloud }
            if ICloudPreference.isAvailable && syncsWithICloud != ModelContainerFactory.canSyncWithICloud {
                LabeledContent {
                    Button("Relaunch") { Relauncher.relaunch() }
                } label: {
                    Label("Restart SamBar to apply", systemImage: "arrow.clockwise")
                }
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

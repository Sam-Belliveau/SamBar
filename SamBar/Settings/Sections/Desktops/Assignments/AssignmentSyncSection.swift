import SwiftUI

/// Status of macOS's own assignment table, with Apply and Import.
struct AssignmentSyncSection: View {
    @Environment(AssignmentCoordinator.self) private var coordinator
    @Environment(GeneralSettings.self) private var general
    @State private var importMessage: String?

    var body: some View {
        @Bindable var general = general
        SettingsGroup(
            "Desktop Assignments",
            systemImage: "square.grid.3x1.below.line.grid.1x2",
            footer: "Applying restarts the Dock."
        ) {
            SettingsPicker(
                title: "Update macOS",
                icon: "arrow.triangle.2.circlepath",
                selection: $general.assignmentSyncMode
            )
            LabeledContent {
                HStack {
                    Button("Import from macOS") {
                        Task {
                            let count = await coordinator.importFromSystem()
                            importMessage = "Imported \(count) apps"
                        }
                    }
                    Button("Apply Now") { Task { await coordinator.applyNow() } }
                        .disabled(coordinator.status == .inSync || coordinator.status == .applying)
                }
            } label: {
                Label(statusText, systemImage: statusImage)
                if let importMessage { Text(importMessage) }
            }
        }
    }

    private var statusText: String {
        switch coordinator.status {
        case .waitingForDesktops: "Reading desktops…"
        case .inSync: "macOS matches these assignments"
        case let .pending(changes): "\(changes) app\(changes == 1 ? "" : "s") to update in macOS"
        case .applying: "Applying…"
        }
    }

    private var statusImage: String {
        coordinator.status == .inSync ? "checkmark.circle" : "exclamationmark.circle"
    }
}

import SwiftUI

/// Status of macOS's own assignment table, with Apply and Import.
struct AssignmentSyncSection: View {
    @Environment(AssignmentCoordinator.self) private var coordinator
    @Environment(GeneralSettings.self) private var general
    @State private var importMessage: String?

    var body: some View {
        @Bindable var general = general
        Section {
            Picker("Update macOS assignments", selection: $general.assignmentSyncMode) {
                ForEach(AssignmentSyncMode.allCases) { Text($0.title).tag($0) }
            }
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
                Text(statusText)
                if let importMessage { Text(importMessage) }
            }
        } header: {
            Text("macOS Sync")
        } footer: {
            Text("Drag apps between desktops. Applying restarts the Dock, which is how macOS reloads assignments.")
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
}

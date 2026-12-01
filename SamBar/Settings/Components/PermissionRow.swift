import SwiftUI

/// A permission with its status and a button to grant it.
struct PermissionRow: View {
    let title: String
    let systemImage: String
    let explanation: String
    let isGranted: Bool
    let grant: @MainActor () -> Void

    var body: some View {
        LabeledContent {
            if isGranted {
                Label("Granted", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Button("Grant…", action: grant)
            }
        } label: {
            Label(title, systemImage: systemImage)
            Text(explanation)
        }
    }
}

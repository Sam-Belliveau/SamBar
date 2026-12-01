import SwiftUI

/// A searchable list of installed apps.
struct AppPickerSheet: View {
    let onPick: @MainActor (InstalledApp) -> Void

    @Environment(AppCatalogModel.self) private var catalog
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    var body: some View {
        NavigationStack {
            List(filtered) { app in
                Button {
                    onPick(app)
                    dismiss()
                } label: {
                    HStack {
                        AppIconView(bundleURL: app.url, size: 24)
                        Text(app.name)
                        Spacer()
                        Text(app.bundleID).font(.caption).foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .searchable(text: $search, placement: .toolbar)
            .navigationTitle("Add Application")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
        .frame(width: 480, height: 520)
    }

    private var filtered: [InstalledApp] {
        guard !search.isEmpty else { return catalog.apps }
        return catalog.apps.filter {
            $0.name.localizedStandardContains(search) || $0.bundleID.localizedStandardContains(search)
        }
    }
}

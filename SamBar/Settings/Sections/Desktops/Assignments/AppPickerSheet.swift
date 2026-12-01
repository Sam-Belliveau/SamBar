import SwiftUI

/// A searchable list of installed apps.
struct AppPickerSheet: View {
    let onPick: @MainActor (InstalledApp) -> Void

    @Environment(AppCatalogModel.self) private var catalog
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text("Add Application").font(.title3.bold())
                Spacer()
                TextField("Search", text: $search, prompt: Text("Search"))
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
            }
            .padding(16)
            Divider()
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
            Divider()
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }.keyboardShortcut(.cancelAction)
            }
            .padding(12)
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

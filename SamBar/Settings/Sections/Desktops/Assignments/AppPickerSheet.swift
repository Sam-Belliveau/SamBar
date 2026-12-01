import SwiftUI

/// A searchable list of installed apps. Select one and click Add, press Return,
/// or double-click it.
struct AppPickerSheet: View {
    let onPick: @MainActor (InstalledApp) -> Void

    @Environment(AppCatalogModel.self) private var catalog
    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var selection: InstalledApp.ID?
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Text("Add App").font(.title3.bold())
                Spacer()
                TextField("Search", text: $search, prompt: Text("Search"))
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 200)
                    .focused($isSearchFocused)
            }
            .padding(16)
            Divider()
            list
            Divider()
            HStack {
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Add") { pick(selection) }
                    .keyboardShortcut(.defaultAction)
                    .disabled(selection == nil)
            }
            .padding(12)
        }
        .frame(width: 480, height: 520)
        .onAppear { isSearchFocused = true }
    }

    @ViewBuilder private var list: some View {
        let apps = filtered
        if apps.isEmpty && !search.isEmpty {
            ContentUnavailableView.search(text: search)
        } else {
            List(apps, selection: $selection) { app in
                HStack {
                    AppIconView(bundleURL: app.url, size: 24)
                    Text(app.name)
                    Spacer()
                    Text(app.bundleID).font(.caption).foregroundStyle(.secondary)
                }
            }
            .contextMenu(forSelectionType: InstalledApp.ID.self) { _ in
                EmptyView()
            } primaryAction: { ids in
                pick(ids.first)
            }
        }
    }

    private func pick(_ id: InstalledApp.ID?) {
        guard let app = catalog.apps.first(where: { $0.id == id }) else { return }
        onPick(app)
        dismiss()
    }

    private var filtered: [InstalledApp] {
        guard !search.isEmpty else { return catalog.apps }
        return catalog.apps.filter {
            $0.name.localizedStandardContains(search) || $0.bundleID.localizedStandardContains(search)
        }
    }
}

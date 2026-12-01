import SwiftData
import SwiftUI

/// One desktop's name and rules. Rules can be dragged in from other desktops.
struct DesktopGroupSection: View {
    let number: Int
    let group: DesktopGroup?

    @Environment(\.modelContext) private var context
    @State private var isPickingApp = false
    @State private var isDropTarget = false

    private var editor: AssignmentEditor { AssignmentEditor(context: context) }

    var body: some View {
        Section {
            ForEach(group?.sortedRules ?? []) { rule in
                RuleRow(rule: rule, editor: editor)
                    .draggable(rule.uuid.uuidString)
                    .dropDestination(for: String.self) { ids, _ in move(ids) }
            }
            if (group?.rules ?? []).isEmpty {
                Text("Drag apps here, or add one below")
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .dropDestination(for: String.self) { ids, _ in move(ids) }
            }
            HStack {
                Button("Application", systemImage: "plus") { isPickingApp = true }
                Button("Regex", systemImage: "plus") { editor.addPattern(to: number) }
            }
            .buttonStyle(.borderless)
        } header: {
            header
                .dropDestination(for: String.self) { ids, _ in
                    move(ids)
                    return true
                } isTargeted: { isDropTarget = $0 }
        }
        .sheet(isPresented: $isPickingApp) {
            AppPickerSheet { app in editor.addApp(app, to: number) }
        }
    }

    private var header: some View {
        HStack {
            Text(number == DesktopGroup.allDesktops ? "All Desktops" : "Desktop \(number)")
                .foregroundStyle(isDropTarget ? Color.accentColor : .primary)
            if number != DesktopGroup.allDesktops {
                TextField("Name", text: nameBinding, prompt: Text("Name"))
                    .labelsHidden()
                    .textFieldStyle(.plain)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var nameBinding: Binding<String> {
        Binding(get: { group?.name ?? "" }, set: { editor.rename(desktop: number, to: $0) })
    }

    private func move(_ ids: [String]) {
        editor.move(ids, to: number)
    }
}

import SwiftData
import SwiftUI

/// One desktop's name and rules, collapsible. Rules can be dragged here from
/// other desktops by dropping them anywhere on the group.
struct DesktopGroupSection: View {
    let number: Int
    let group: DesktopGroup?

    @Environment(\.modelContext) private var context
    @State private var isPickingApp = false
    @State private var isDropTarget = false

    private var editor: AssignmentEditor { AssignmentEditor(context: context) }
    private var isAllDesktops: Bool { number == DesktopGroup.allDesktops }

    var body: some View {
        SettingsGroup(title, systemImage: icon) {
            if !isAllDesktops {
                TextField("Name", text: nameBinding, prompt: Text("Name"))
                    .labelsHidden()
                    .textFieldStyle(.plain)
                    .foregroundStyle(.secondary)
                    .fixedSize()
            }
        } content: {
            ForEach(group?.sortedRules ?? []) { rule in
                RuleRow(rule: rule, editor: editor)
                    .draggable(rule.uuid.uuidString)
            }
            if (group?.rules ?? []).isEmpty {
                Text("Drag apps here, or add one below")
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack {
                Button("Application", systemImage: "plus") { isPickingApp = true }
                Button("Regex", systemImage: "plus") { editor.addPattern(to: number) }
            }
            .buttonStyle(.borderless)
        }
        .background(isDropTarget ? Color.accentColor.opacity(0.12) : .clear, in: .rect(cornerRadius: 12))
        .dropDestination(for: String.self) { ids, _ in
            editor.move(ids, to: number)
            return true
        } isTargeted: { isDropTarget = $0 }
        .sheet(isPresented: $isPickingApp) {
            AppPickerSheet { app in editor.addApp(app, to: number) }
        }
    }

    private var title: String {
        isAllDesktops ? "All Desktops" : "Desktop \(number)"
    }

    private var icon: String {
        isAllDesktops ? "square.stack.3d.up" : "\(min(number, 50)).square"
    }

    private var nameBinding: Binding<String> {
        Binding(get: { group?.name ?? "" }, set: { editor.rename(desktop: number, to: $0) })
    }
}

import SwiftUI

/// The "Switch to Desktop N" shortcuts SamBar presses to change desktops.
///
/// These are macOS's own Mission Control shortcuts, so edits here also show in
/// System Settings, and the desktop labels in the bar follow them.
struct DesktopShortcutsGroup: View {
    @Environment(DesktopsModel.self) private var desktops

    var body: some View {
        SettingsGroup(
            "Switching Shortcuts",
            systemImage: "command",
            footer: "macOS's own Mission Control shortcuts. SamBar presses them when you click a desktop.",
            startsExpanded: false
        ) {
            ForEach(desktopNumbers, id: \.self) { number in
                LabeledContent {
                    ShortcutRecorder(shortcut: binding(for: number))
                } label: {
                    Label("Desktop \(number)", systemImage: "rectangle.on.rectangle")
                }
            }
            LabeledContent {
                Button("Restore Defaults") {
                    ShortcutRepair.restoreDefaults()
                    desktops.reloadShortcuts()
                }
            } label: {
                Label("Default shortcuts", systemImage: "arrow.counterclockwise")
                Text("⌘1…⌘0, then ⇧⌘1…⇧⌘6")
            }
        }
    }

    /// Every existing desktop, plus any further ones that already have a shortcut.
    private var desktopNumbers: [Int] {
        let highest = max(desktops.desktopCount, desktops.shortcuts.keys.max() ?? 0, 1)
        return Array(1...min(highest, MissionControlShortcuts.supportedDesktopCount))
    }

    private func binding(for number: Int) -> Binding<KeyCombo?> {
        Binding {
            desktops.shortcuts[number]
        } set: { combo in
            MissionControlShortcuts.save([number: combo])
            desktops.reloadShortcuts()
        }
    }
}

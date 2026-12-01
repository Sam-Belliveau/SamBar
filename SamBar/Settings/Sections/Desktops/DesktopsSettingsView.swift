import SwiftData
import SwiftUI

/// What the desktop pills show, which apps belong on which desktop, and
/// (at the bottom, collapsed) advanced options.
struct DesktopsSettingsView: View {
    @Environment(DesktopsModel.self) private var desktops
    @Query(sort: \DesktopGroup.desktopNumber) private var groups: [DesktopGroup]

    var body: some View {
        SettingsPage {
            DesktopLabelsGroup()
            DesktopAppsGroup()
            AssignmentSyncSection()
            ForEach(desktopNumbers, id: \.self) { number in
                DesktopGroupSection(number: number, group: groups.first { $0.desktopNumber == number })
            }
            DesktopsAdvancedGroup()
        }
    }

    /// Every existing desktop plus any with saved rules, then "All Desktops".
    private var desktopNumbers: [Int] {
        let highest = max(desktops.desktopCount, groups.map(\.desktopNumber).max() ?? 0, 1)
        return Array(1...highest) + [DesktopGroup.allDesktops]
    }
}

/// The text at the start of each desktop pill.
private struct DesktopLabelsGroup: View {
    @Environment(DesktopSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        SettingsGroup("Labels", systemImage: "tag") {
            SettingsPicker(title: "Show", icon: "textformat", selection: $settings.labelStyle)
            Toggle(isOn: $settings.showsEmptyDesktops) {
                Label("Show desktops with no windows", systemImage: "rectangle.dashed")
            }
        }
    }
}

/// Which app icons appear, in what order, and what marks them.
private struct DesktopAppsGroup: View {
    @Environment(DesktopSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        SettingsGroup("Apps", systemImage: "app.badge") {
            SettingsPicker(title: "Order", icon: "arrow.up.arrow.down", selection: $settings.iconOrder)
            LabeledContent {
                HStack(spacing: 12) {
                    IconCollapsePreview(count: settings.collapsedIconCount)
                        .animation(.snappy, value: settings.collapsedIconCount)
                    PlusMinusButtons(value: $settings.collapsedIconCount, range: 1...12)
                }
            } label: {
                Label("Icons before collapsing", systemImage: "ellipsis.rectangle")
            }
            Toggle(isOn: $settings.showsVisitingBadge) {
                Label("Mark visiting windows", systemImage: "smallcircle.filled.circle")
            }
        }
    }
}

/// Monitoring and shortcut repair, collapsed by default.
private struct DesktopsAdvancedGroup: View {
    @Environment(GeneralSettings.self) private var general
    @Environment(DesktopsModel.self) private var desktops
    @Environment(SettingsStore.self) private var store

    var body: some View {
        @Bindable var general = general
        SettingsGroup("Advanced", systemImage: "slider.horizontal.3", startsExpanded: false) {
            SettingsSlider(
                title: "Window scan interval",
                icon: "arrow.triangle.2.circlepath",
                value: $general.windowScanInterval,
                range: 0.25...5,
                step: 0.25,
                unit: .seconds
            )
            LabeledContent {
                Button("Restore") {
                    ShortcutRepair.restoreDefaults()
                    desktops.reloadShortcuts()
                }
            } label: {
                Label("Mission Control shortcuts", systemImage: "command")
                Text("⌘1…⌘0, then ⌘⇧1…⌘⇧6")
            }
            LabeledContent {
                Button("Restore Defaults") { store.restoreDefaults(.desktops) }
            } label: {
                Label("All desktop settings", systemImage: "arrow.counterclockwise")
            }
        }
    }
}

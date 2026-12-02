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
                DesktopGroupSection(
                    number: number,
                    group: groups.first { $0.desktopNumber == number },
                    destinations: desktopNumbers
                )
            }
            DesktopShortcutsGroup()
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
            SettingsPicker(title: "Desktop label", icon: "tag", selection: $settings.labelStyle)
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
            SettingsPicker(title: "Icon order", icon: "arrow.up.arrow.down", selection: $settings.iconOrder)
            LabeledContent {
                HStack(spacing: 12) {
                    IconCollapsePreview(count: settings.collapsedIconCount)
                        .animation(.snappy, value: settings.collapsedIconCount)
                    PlusMinusButtons(
                        title: "icons before collapsing",
                        value: $settings.collapsedIconCount,
                        range: 1...12
                    )
                }
            } label: {
                Label("Icons before collapsing", systemImage: "ellipsis.rectangle")
            }
            Toggle(isOn: $settings.showsVisitingBadge) {
                Label("Mark visiting windows", systemImage: "smallcircle.filled.circle")
            }
        }
        SettingsGroup(
            "Dragging",
            systemImage: "hand.draw",
            footer: "Drag a window by its title bar onto a desktop pill to take it to that desktop."
        ) {
            Toggle(isOn: $settings.switchesWhileDragging) {
                Label("Switch desktops while dragging", systemImage: "rectangle.2.swap")
            }
            if settings.switchesWhileDragging {
                SettingsSlider(
                    title: "Hold over a desktop for",
                    icon: "timer",
                    value: $settings.dragSwitchDelay,
                    range: 0.1...1,
                    step: 0.05,
                    unit: .seconds
                )
            }
        }
    }
}

/// Monitoring, collapsed by default.
private struct DesktopsAdvancedGroup: View {
    @Environment(GeneralSettings.self) private var general
    @Environment(SettingsStore.self) private var store

    var body: some View {
        @Bindable var general = general
        SettingsGroup("Advanced", systemImage: "slider.horizontal.3", startsExpanded: false) {
            SettingsSlider(
                title: "Window scan interval",
                icon: "magnifyingglass",
                value: $general.windowScanInterval,
                range: 0.25...5,
                step: 0.25,
                unit: .seconds
            )
            RestoreDefaultsRow(title: "desktop settings") { store.restoreDefaults(.desktops) }
        }
    }
}

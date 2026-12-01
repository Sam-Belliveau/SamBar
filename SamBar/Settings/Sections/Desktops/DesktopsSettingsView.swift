import SwiftUI

/// Label, font, icons and badges of the desktop pills.
struct DesktopsSettingsView: View {
    @Environment(DesktopSettings.self) private var settings
    @Environment(DesktopsModel.self) private var desktops
    @Environment(SettingsStore.self) private var store

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section("Label") {
                Picker("Show", selection: $settings.labelStyle) {
                    ForEach(DesktopLabelStyle.allCases) { Text($0.title).tag($0) }
                }
                FontFamilyPicker(title: "Font", family: $settings.fontFamily)
                Picker("Weight", selection: $settings.fontWeight) {
                    ForEach(FontWeight.allCases) { Text($0.title).tag($0) }
                }
                SettingsSlider(title: "Font size", value: $settings.fontSize, range: 9...24)
            }
            Section("App Icons") {
                SettingsSlider(
                    title: "Icon size",
                    value: $settings.iconScale,
                    range: 0.6...2.5,
                    step: 0.05,
                    unit: "× font"
                )
                SettingsSlider(title: "Icon spacing", value: $settings.iconSpacing, range: 0...16)
                Picker("Style", selection: $settings.iconStyle) {
                    ForEach(AppIconStyle.allCases) { Text($0.title).tag($0) }
                }
                Picker("Order", selection: $settings.iconOrder) {
                    ForEach(AppIconOrder.allCases) { Text($0.title).tag($0) }
                }
                Stepper(
                    "Show \(settings.collapsedIconCount) icons, then ⋯",
                    value: $settings.collapsedIconCount,
                    in: 1...20
                )
            }
            Section {
                Toggle("Mark visiting windows", isOn: $settings.showsVisitingBadge)
                ColorPicker("Badge color", selection: $settings.visitingBadgeHex.asColor)
                    .disabled(!settings.showsVisitingBadge)
                Toggle("Show desktops with no windows", isOn: $settings.showsEmptyDesktops)
            } header: {
                Text("Badges")
            } footer: {
                Text("A visiting window is on a different desktop than Desktop Assignments puts its app on.")
            }
            Section {
                DisclosureGroup("Advanced") {
                    LabeledContent("Mission Control shortcuts") {
                        Button("Restore ⌘1…⌘0, ⌘⇧1…⌘⇧6") {
                            ShortcutRepair.restoreDefaults()
                            desktops.reloadShortcuts()
                        }
                    }
                }
            }
            Section {
                Button("Restore Default Desktop Settings") { store.restoreDefaults(.desktops) }
            }
        }
    }
}

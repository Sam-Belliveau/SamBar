import SwiftUI

/// Fine-grained colors and details, collapsed by default.
struct StyleAdvancedGroup: View {
    @Environment(StyleSettings.self) private var style
    @Environment(SettingsStore.self) private var store

    var body: some View {
        @Bindable var style = style
        SettingsGroup("Advanced", systemImage: "slider.horizontal.3", startsExpanded: false) {
            Toggle(isOn: $style.stacksInnerPills) {
                Label("Stack labels and times in inner pills", icon: .glyph(.innerPills))
            }
            if style.stacksInnerPills {
                SettingsColorRow(title: "Inner pill fill", icon: "capsule.fill", hex: $style.innerTintHex)
            }
            SettingsColorRow(title: "Visiting badge", icon: "circle.fill", hex: $style.badgeHex)
            SettingsSlider(
                title: "Animation",
                icon: "sparkles",
                value: $style.animationDuration,
                range: 0...1,
                step: 0.05,
                unit: .seconds
            )
            RestoreDefaultsRow(title: "style settings") { store.restoreDefaults(.style) }
        }
    }
}

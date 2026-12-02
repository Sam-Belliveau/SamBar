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
            SettingsColorRow(title: "Visiting badge", icon: "circle.fill", hex: $style.badgeHex)
            SettingsSlider(
                title: "Animation",
                icon: "sparkles",
                value: $style.animationDuration,
                range: 0...1,
                step: 0.05,
                unit: .seconds
            )
            SettingsSlider(
                title: "Pills grow under the pointer",
                icon: "arrow.up.left.and.arrow.down.right",
                value: $style.hoverGrowth,
                range: 0...0.1,
                step: 0.01,
                unit: .percent
            )
            SettingsSlider(
                title: "Icons grow under the pointer",
                icon: "app.badge",
                value: $style.iconHoverGrowth,
                range: 0...0.3,
                step: 0.01,
                unit: .percent
            )
            RestoreDefaultsRow(title: "style settings") { store.restoreDefaults(.style) }
        }
    }
}

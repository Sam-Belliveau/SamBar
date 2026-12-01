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
                ColorPicker(selection: $style.innerTintHex.asColor) {
                    Label("Inner pill fill", systemImage: "capsule.fill")
                }
            }
            SettingsSlider(
                title: "Outline width",
                icon: .glyph(.outline),
                value: $style.borderWidth,
                range: 0...3,
                step: 0.5
            )
            ColorPicker(selection: $style.activeBorderHex.asColor) {
                Label("Active outline", systemImage: "capsule")
            }
            ColorPicker(selection: $style.borderHex.asColor) {
                Label("Inactive outline", systemImage: "capsule")
            }
            ColorPicker(selection: $style.badgeHex.asColor) {
                Label("Visiting badge", systemImage: "circle.fill")
            }
            SettingsSlider(
                title: "Animation",
                icon: "timer",
                value: $style.animationDuration,
                range: 0...1,
                step: 0.05,
                unit: .seconds
            )
            LabeledContent {
                Button("Restore Defaults") { store.restoreDefaults(.style) }
            } label: {
                Label("All style settings", systemImage: "arrow.counterclockwise")
            }
        }
    }
}

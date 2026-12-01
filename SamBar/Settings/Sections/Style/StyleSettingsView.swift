import SwiftUI

/// Pill shape, material, spacing and colors.
struct StyleSettingsView: View {
    @Environment(StyleSettings.self) private var style
    @Environment(SettingsStore.self) private var store

    var body: some View {
        @Bindable var style = style
        Form {
            Section("Pills") {
                Picker("Placement", selection: $style.placement) {
                    ForEach(PillPlacement.allCases) { Text($0.title).tag($0) }
                }
                Picker("Material", selection: $style.material) {
                    ForEach(PillMaterial.allCases) { Text($0.title).tag($0) }
                }
                ColorPicker("Tint", selection: $style.tintHex.asColor)
                ColorPicker("Active tint", selection: $style.activeTintHex.asColor)
                Toggle("Stack label and time in inner pills", isOn: $style.stacksInnerPills)
                ColorPicker("Inner pill fill", selection: $style.innerTintHex.asColor)
                    .disabled(!style.stacksInnerPills)
                SettingsSlider(
                    title: "Corner roundness",
                    value: $style.cornerRoundness.asPercent,
                    range: 0...100,
                    unit: "%"
                )
            }
            Section {
                SettingsSlider(title: "From screen edges", value: $style.edgePadding, range: 0...64)
                SettingsSlider(title: "Between pills", value: $style.pillSpacing, range: 0...32)
                SettingsSlider(title: "Inside pills", value: $style.pillPadding, range: 2...24)
                SettingsSlider(title: "Above content", value: $style.verticalPadding, range: 0...16, step: 0.5)
                if style.placement == .notch {
                    SettingsSlider(
                        title: "Below content",
                        value: $style.notchContentInset,
                        range: 0...12,
                        step: 0.5
                    )
                }
                if style.placement == .floating {
                    SettingsSlider(title: "Above screen bottom", value: $style.floatingLift, range: 0...32)
                }
            } header: {
                Text("Padding")
            } footer: {
                Text("The bar's height follows from the font and icon sizes plus this padding.")
            }
            Section {
                DisclosureGroup("Advanced") {
                    SettingsSlider(title: "Border width", value: $style.borderWidth, range: 0...3, step: 0.5)
                    ColorPicker("Border", selection: $style.borderHex.asColor)
                    ColorPicker("Active border", selection: $style.activeBorderHex.asColor)
                    ColorPicker("Primary text", selection: $style.primaryTextHex.asColor)
                    ColorPicker("Secondary text", selection: $style.secondaryTextHex.asColor)
                    SettingsSlider(
                        title: "Animation",
                        value: $style.animationDuration,
                        range: 0...1,
                        step: 0.05,
                        unit: "s"
                    )
                }
            }
            Section {
                Button("Restore Default Style") { store.restoreDefaults(.style) }
            } footer: {
                Text("Tint colors include opacity: lower it in the color picker for a more see-through bar.")
            }
        }
    }
}

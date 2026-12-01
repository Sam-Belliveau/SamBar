import SwiftUI

/// What pills are made of and where they sit.
struct StyleAppearanceGroup: View {
    @Environment(StyleSettings.self) private var style

    var body: some View {
        @Bindable var style = style
        SettingsGroup("Appearance", systemImage: "sparkles") {
            VisualOptionPicker(
                title: "Placement",
                systemImage: "rectangle.bottomhalf.inset.filled",
                selection: $style.placement,
                options: PillPlacement.allCases,
                name: \.title
            ) { StylePreview(placement: $0, material: style.material) }
            VisualOptionPicker(
                title: "Material",
                systemImage: "circle.lefthalf.filled",
                selection: $style.material,
                options: PillMaterial.allCases,
                name: \.title
            ) { StylePreview(placement: style.placement, material: $0) }
            SettingsColorRow(title: "Dimming", icon: "circle.lefthalf.filled", hex: $style.dimmingHex)
            SettingsColorRow(title: "Active fill", icon: "capsule.fill", hex: $style.activeFillHex)
            SettingsColorRow(title: "Active outline", icon: .glyph(.outline), hex: $style.activeBorderHex)
            SettingsColorRow(title: "Inactive outline", icon: "capsule", hex: $style.borderHex)
            SettingsSlider(
                title: "Outline width",
                icon: "lineweight",
                value: $style.borderWidth,
                range: 0...3,
                step: 0.5
            )
            SettingsSlider(
                title: "Corner roundness",
                icon: .glyph(.roundness),
                value: $style.cornerRoundness,
                range: 0...1,
                step: 0.05,
                unit: .percent
            )
        }
    }
}

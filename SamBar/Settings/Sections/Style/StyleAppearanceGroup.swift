import SwiftUI

/// Where pills sit and how their glass looks.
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
            VisualOptionPicker(
                title: "Frost",
                systemImage: "drop",
                selection: $style.glassFrost,
                options: GlassFrost.allCases,
                name: \.title
            ) { StylePreview(placement: style.placement, material: style.material, frost: $0) }
            SettingsSlider(
                title: "Refraction",
                icon: "circle.dotted.circle",
                value: $style.glassRefraction,
                range: 0...30,
                step: 0.5,
                unit: .percent
            )
            SettingsSlider(
                title: "Refraction reach",
                icon: "arrow.down.right.and.arrow.up.left",
                value: $style.glassRefractionReach,
                range: 0...10,
                step: 0.1,
                unit: .percent
            )
            SettingsSlider(
                title: "Active edge",
                icon: .glyph(.outline),
                value: $style.edgeHighlight,
                range: 0...2,
                step: 0.05,
                unit: .percent
            )
            SettingsSlider(
                title: "Inactive edge",
                icon: .glyph(.outline),
                value: $style.inactiveEdge,
                range: 0...1,
                step: 0.05,
                unit: .percent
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

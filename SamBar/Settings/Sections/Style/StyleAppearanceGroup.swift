import SwiftUI

/// Where pills sit and how they look.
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
            ) { StylePreview(placement: $0) }
            SettingsColorRow(title: "Fill", icon: "paintbrush", hex: $style.fillHex)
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

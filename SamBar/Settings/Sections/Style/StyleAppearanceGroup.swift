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
            ) { StylePreview(placement: $0) }
            VisualOptionPicker(
                title: "Glass",
                systemImage: "circle.lefthalf.filled",
                selection: $style.glassTone,
                options: GlassTone.allCases,
                name: \.title
            ) { StylePreview(placement: style.placement, tone: $0) }
            SettingsSlider(
                title: "Blur",
                icon: "drop",
                value: $style.glassBlur,
                range: 0...GlassTone.appKitBlur,
                step: 0.25
            )
            SettingsSlider(
                title: "Refraction",
                icon: "circle.dotted.circle",
                value: $style.glassRefraction,
                range: 0...1.5,
                step: 0.05,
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

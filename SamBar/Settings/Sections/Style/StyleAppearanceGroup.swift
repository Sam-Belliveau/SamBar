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
            ) { PlacementPreview(placement: $0) }
            VisualOptionPicker(
                title: "Material",
                systemImage: "circle.lefthalf.filled",
                selection: $style.material,
                options: PillMaterial.allCases,
                name: \.title
            ) { MaterialPreview(material: $0) }
            Picker(selection: $style.appearance) {
                ForEach(BarAppearance.allCases) { Text($0.title).tag($0) }
            } label: {
                Label("Glass", systemImage: "circle.righthalf.filled")
            }
            .pickerStyle(.segmented)
            ColorPicker(selection: $style.tintHex.asColor) {
                Label("Tint", systemImage: "drop")
            }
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

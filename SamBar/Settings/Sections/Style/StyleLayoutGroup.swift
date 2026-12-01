import SwiftUI

/// The numbers all of the bar's geometry derives from.
struct StyleLayoutGroup: View {
    @Environment(StyleSettings.self) private var style

    var body: some View {
        @Bindable var style = style
        SettingsGroup("Layout", systemImage: "square.dashed") {
            SettingsSlider(
                title: "Spacing",
                icon: .glyph(.spacing),
                value: $style.spacing,
                range: 0...16
            )
            SettingsSlider(
                title: "Padding beside content",
                icon: .glyph(.horizontalPadding),
                value: $style.horizontalPadding,
                range: 0...16
            )
            SettingsSlider(
                title: "Padding above content",
                icon: .glyph(.verticalPadding),
                value: $style.verticalPadding,
                range: 0...16
            )
            SettingsSlider(
                title: "Padding below content",
                icon: .glyph(.bottomPadding),
                value: $style.bottomPadding,
                range: 0...16,
                step: 0.5
            )
        }
    }
}

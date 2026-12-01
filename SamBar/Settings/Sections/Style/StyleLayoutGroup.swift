import SwiftUI

/// The two numbers all of the bar's geometry derives from.
struct StyleLayoutGroup: View {
    @Environment(StyleSettings.self) private var style

    var body: some View {
        @Bindable var style = style
        SettingsGroup(
            "Layout",
            systemImage: "square.dashed",
            footer: "Spacing surrounds every pill: between pills, at the screen's edges, and between "
                + "windows and the bar. Padding surrounds the content inside a pill; notch pills use "
                + "half of it above the content and none below, where they meet the screen edge. "
                + "The bar's height follows from the text size and padding."
        ) {
            SettingsSlider(
                title: "Spacing",
                icon: .glyph(.spacing),
                value: $style.spacing,
                range: 0...16
            )
            SettingsSlider(
                title: "Padding",
                icon: .glyph(.padding),
                value: $style.padding,
                range: 0...16
            )
        }
    }
}

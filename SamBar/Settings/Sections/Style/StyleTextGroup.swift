import SwiftUI

/// One font for the whole bar, at two weights.
struct StyleTextGroup: View {
    @Environment(StyleSettings.self) private var style

    var body: some View {
        @Bindable var style = style
        SettingsGroup("Text", systemImage: "textformat.size") {
            FontFamilyPicker(family: $style.fontFamily)
            SettingsSlider(
                title: "Size",
                icon: "textformat.size.larger",
                value: $style.fontSize,
                range: 10...24
            )
            SettingsPicker(title: "Labels and times", icon: "bold", selection: $style.strongWeight)
            SettingsPicker(title: "Event titles", icon: "character", selection: $style.titleWeight)
            Toggle(isOn: $style.usesAutomaticTextColor) {
                Label("Automatic color", systemImage: "circle.lefthalf.filled.inverse")
            }
            if !style.usesAutomaticTextColor {
                SettingsColorRow(title: "Label and time color", icon: "paintpalette", hex: $style.primaryTextHex)
                SettingsColorRow(title: "Event title color", icon: "paintpalette", hex: $style.secondaryTextHex)
            }
        }
    }
}

/// App icon size and tinting.
struct StyleIconsGroup: View {
    @Environment(StyleSettings.self) private var style

    var body: some View {
        @Bindable var style = style
        SettingsGroup("Icons", systemImage: "app.dashed") {
            SettingsSlider(
                title: "Size",
                icon: .glyph(.iconSize),
                value: $style.iconSizeRatio,
                range: 0.5...2,
                step: 0.05,
                unit: .percent
            )
            SettingsPicker(title: "Color", icon: "swatchpalette", selection: $style.iconStyle)
        }
    }
}

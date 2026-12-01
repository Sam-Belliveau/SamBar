import SwiftUI

/// One font family for the whole bar, with separate sizes for desktop labels
/// and calendar text, at two weights.
struct StyleTextGroup: View {
    @Environment(StyleSettings.self) private var style

    var body: some View {
        @Bindable var style = style
        SettingsGroup("Text", systemImage: "textformat.size") {
            FontFamilyPicker(family: $style.fontFamily)
            SettingsSlider(
                title: "Desktop label size",
                icon: "textformat.size.larger",
                value: $style.fontSize,
                range: 10...24
            )
            SettingsSlider(
                title: "Calendar text size",
                icon: "textformat.size.smaller",
                value: $style.calendarFontSize,
                range: 10...24
            )
            SettingsPicker(title: "Label weight", icon: "bold", selection: $style.strongWeight)
            SettingsPicker(title: "Title weight", icon: "textformat", selection: $style.titleWeight)
            Toggle(isOn: $style.usesAutomaticTextColor) {
                Label("Automatic color", systemImage: "circle.lefthalf.filled.inverse")
            }
            if !style.usesAutomaticTextColor {
                SettingsColorRow(title: "Label and time color", icon: "paintpalette", hex: $style.primaryTextHex)
                SettingsColorRow(title: "Event title color", icon: "text.alignleft", hex: $style.secondaryTextHex)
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
                value: $style.iconSize,
                range: 12...48
            )
            SettingsPicker(title: "Color", icon: "swatchpalette", selection: $style.iconStyle)
        }
    }
}

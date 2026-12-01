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
            Picker(selection: $style.strongWeight) {
                ForEach(FontWeight.allCases) { Text($0.title).tag($0) }
            } label: {
                Label("Labels and times", systemImage: "bold")
            }
            Picker(selection: $style.regularWeight) {
                ForEach(FontWeight.allCases) { Text($0.title).tag($0) }
            } label: {
                Label("Event titles", systemImage: "character")
            }
            Toggle(isOn: $style.usesAutomaticTextColor) {
                Label("Automatic color", systemImage: "circle.lefthalf.filled.inverse")
                Text("Adapts to what's behind the glass.")
            }
            if !style.usesAutomaticTextColor {
                ColorPicker(selection: $style.primaryTextHex.asColor) {
                    Label("Labels and times", systemImage: "paintpalette")
                }
                ColorPicker(selection: $style.secondaryTextHex.asColor) {
                    Label("Event titles", systemImage: "paintpalette")
                }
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
                title: "Size (relative to text)",
                icon: .glyph(.iconSize),
                value: $style.iconScale,
                range: 0.75...2,
                step: 0.05,
                unit: .percent
            )
            Picker(selection: $style.iconStyle) {
                ForEach(AppIconStyle.allCases) { Text($0.title).tag($0) }
            } label: {
                Label("Color", systemImage: "swatchpalette")
            }
        }
    }
}

import SwiftUI

/// Every visual setting, grouped from the broadest (what pills are made of)
/// to the most specific (calendar titles), with rarely needed ones under Advanced.
struct StyleSettingsView: View {
    var body: some View {
        SettingsPage {
            StyleAppearanceGroup()
            StyleLayoutGroup()
            StyleTextGroup()
            StyleIconsGroup()
            StyleEventsGroup()
            StyleGlassGroup()
            StyleAdvancedGroup()
        }
    }
}

import AppKit
import SwiftUI

/// Picks an installed font family; an empty string means the system font.
struct FontFamilyPicker: View {
    @Binding var family: String

    var body: some View {
        Picker(selection: $family) {
            Text("System (SF Pro)").tag("")
            Divider()
            ForEach(NSFontManager.shared.availableFontFamilies, id: \.self) { name in
                Text(name).tag(name)
            }
        } label: {
            Label("Font", systemImage: "textformat")
        }
    }
}

import SwiftUI

/// The icon at the start of a settings row: an SF Symbol where one says it
/// clearly, or a small drawn diagram of what the setting changes.
enum SettingIcon: ExpressibleByStringLiteral {
    case symbol(String)
    case glyph(SettingGlyph)

    init(stringLiteral name: String) {
        self = .symbol(name)
    }
}

struct SettingIconView: View {
    let icon: SettingIcon

    var body: some View {
        switch icon {
        case let .symbol(name): Image(systemName: name)
        case let .glyph(glyph): SettingGlyphView(glyph: glyph)
        }
    }
}

extension Label where Title == Text, Icon == SettingIconView {
    init(_ title: String, icon: SettingIcon) {
        self.init { Text(title) } icon: { SettingIconView(icon: icon) }
    }
}

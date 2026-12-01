import AppKit
import SwiftUI

/// Font weights offered in settings, persisted by name.
enum FontWeight: String, Codable, CaseIterable, Identifiable, Sendable {
    case regular, medium, semibold, bold, heavy

    var id: Self { self }
    var title: String { rawValue.capitalized }

    var nsWeight: NSFont.Weight {
        switch self {
        case .regular: .regular
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        case .heavy: .heavy
        }
    }
}

/// A complete font description. Both SwiftUI rendering and width measurement are
/// derived from the same `NSFont`, so measured widths always match drawn text.
struct FontSpec: Hashable, Sendable {
    /// An empty family means the system font (SF Pro).
    var family: String
    var size: Double
    var weight: FontWeight

    var nsFont: NSFont {
        let fallback = NSFont.systemFont(ofSize: size, weight: weight.nsWeight)
        guard !family.isEmpty else { return fallback }
        let traits: [NSFontDescriptor.TraitKey: Any] = [.weight: weight.nsWeight.rawValue]
        let descriptor = NSFontDescriptor(fontAttributes: [.family: family, .traits: traits])
        return NSFont(descriptor: descriptor, size: size) ?? fallback
    }

    var font: Font { Font(nsFont) }

    /// How far below the line's centre the centre of the capital letters sits.
    /// Text is moved up by this so its visible glyphs, not its line box
    /// (which includes descender space), centre against icons.
    var opticalCenterOffset: CGFloat {
        let font = nsFont
        let capCenterFromTop = font.ascender - font.capHeight / 2
        let lineCenterFromTop = (font.ascender - font.descender) / 2
        return capCenterFromTop - lineCenterFromTop
    }

    /// Height of the capital letters: the visible extent of most bar text.
    var capHeight: CGFloat { nsFont.capHeight }

    /// Height of one line of text, as SwiftUI lays it out.
    var lineHeight: CGFloat {
        let font = nsFont
        return ceil(font.ascender - font.descender + font.leading)
    }
}

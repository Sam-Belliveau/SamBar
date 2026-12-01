import AppKit
import CoreText

/// Measures rendered text width with Core Text, which is thread-safe and gives
/// the same advance widths SwiftUI uses when it draws the string.
enum TextMeasurer {
    static func width(of text: String, font: FontSpec) -> CGFloat {
        guard !text.isEmpty else { return 0 }
        let attributed = NSAttributedString(string: text, attributes: [.font: font.nsFont])
        let line = CTLineCreateWithAttributedString(attributed)
        return ceil(CTLineGetTypographicBounds(line, nil, nil, nil))
    }
}

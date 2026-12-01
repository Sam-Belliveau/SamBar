import AppKit
import SwiftUI

/// Colors are persisted as `#RRGGBBAA` strings: readable in a database browser,
/// trivially Codable, and safe to sync through CloudKit.
enum HexColor {
    /// Parses `#RRGGBB` or `#RRGGBBAA`. Malformed input renders as clear rather than failing.
    static func color(_ hex: String) -> Color {
        Color(nsColor: nsColor(hex))
    }

    static func nsColor(_ hex: String) -> NSColor {
        let digits = hex.trimmingCharacters(in: CharacterSet(charactersIn: "# "))
        guard digits.count == 6 || digits.count == 8, let value = UInt64(digits, radix: 16) else {
            return .clear
        }
        let rgba = digits.count == 6 ? (value << 8) | 0xFF : value
        return NSColor(
            srgbRed: component(rgba, shift: 24),
            green: component(rgba, shift: 16),
            blue: component(rgba, shift: 8),
            alpha: component(rgba, shift: 0)
        )
    }

    static func hex(_ color: Color) -> String {
        hex(NSColor(color))
    }

    static func hex(_ color: NSColor) -> String {
        guard let srgb = color.usingColorSpace(.sRGB) else { return "#00000000" }
        let channels = [srgb.redComponent, srgb.greenComponent, srgb.blueComponent, srgb.alphaComponent]
        return "#" + channels.map(twoHexDigits).joined()
    }

    private static func twoHexDigits(_ channel: CGFloat) -> String {
        let digits = String(Int((channel * 255).rounded()).clamped(to: 0...255), radix: 16, uppercase: true)
        return digits.count == 1 ? "0" + digits : digits
    }

    private static func component(_ rgba: UInt64, shift: UInt64) -> CGFloat {
        CGFloat((rgba >> shift) & 0xFF) / 255
    }
}

extension Binding where Value == String {
    /// Bridges a persisted hex string to the `Color` a `ColorPicker` edits.
    var asColor: Binding<Color> {
        Binding<Color>(
            get: { HexColor.color(wrappedValue) },
            set: { wrappedValue = HexColor.hex($0) }
        )
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

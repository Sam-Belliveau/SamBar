import AppKit
import SwiftData

/// Every visual decision in the bar: surface, geometry, text, icons and
/// calendar title presentation. Pages other than Style hold behaviour only.
///
/// Geometry is deliberately two numbers: `spacing` outside pills and `padding`
/// inside them. Everything else (height, corner clearance, Rectangle's gaps)
/// is derived from these by `BarMetrics`.
@Model
final class StyleSettings: SingletonModel {
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    // MARK: Appearance

    var placementRaw = PillPlacement.notch.rawValue
    var materialRaw = PillMaterial.clearGlass.rawValue
    var appearanceRaw = BarAppearance.dark.rawValue
    /// Tint laid over the material; its opacity sets the tint strength.
    var tintHex = "#00000000"
    /// Corner radius as a fraction of half the pill height: 1 is a full capsule.
    var cornerRoundness = 0.8

    // MARK: Layout

    /// Space around every pill: between pills, to the screen's side edges, to the
    /// bottom edge when floating, and between Rectangle's windows and the bar.
    var spacing = 6.0
    /// Space between a pill's edge and its content, on every side (except the
    /// bottom in notch placement, where content sits on the bezel).
    var padding = 3.0

    // MARK: Text

    var fontFamily = ""
    var fontSize = 14.0
    /// Desktop labels and event times.
    var strongWeightRaw = FontWeight.bold.rawValue
    /// Event titles.
    var titleWeightRaw = FontWeight.semibold.rawValue
    /// Let the glass pick legible text colors for whatever is behind it.
    var usesAutomaticTextColor = true
    var primaryTextHex = "#F5F5F5FF"
    var secondaryTextHex = "#D0D0D0F0"

    // MARK: Icons

    /// Icon size relative to twice the font size (1 = 28 pt icons with 14 pt text),
    /// so icons scale with text.
    var iconSizeRatio = 1.0
    var iconStyleRaw = AppIconStyle.color.rawValue

    // MARK: Calendar events

    /// Event titles take the width of their text up to this; longer titles scroll.
    var maxEventTitleWidth = 160.0
    var marqueeModeRaw = MarqueeMode.always.rawValue
    /// Points per second.
    var marqueeSpeed = 30.0

    // MARK: Advanced

    /// Draw the desktop label and event time as their own pill inside the outer one.
    var stacksInnerPills = true
    var innerTintHex = "#0000004D"
    var borderWidth = 1.0
    var borderHex = "#FFFFFF00"
    var activeBorderHex = "#FFFFFFB3"
    var badgeHex = "#FF453AFF"
    var animationDuration = 0.3

    init() {}
}

extension StyleSettings {
    var strongFont: FontSpec {
        FontSpec(family: fontFamily, size: fontSize, weight: strongWeight)
    }

    var titleFont: FontSpec {
        FontSpec(family: fontFamily, size: fontSize, weight: titleWeight)
    }

    var iconSize: Double {
        (fontSize * 2 * iconSizeRatio).rounded()
    }
}

/// Typed access to options stored as raw strings. Persisting the raw value
/// (instead of the enum) lets schema migrations add options safely: a missing
/// or unrecognised value reads as the default rather than failing to decode.
extension StyleSettings {
    var placement: PillPlacement {
        get { PillPlacement(rawValue: placementRaw) ?? .notch }
        set { placementRaw = newValue.rawValue }
    }
    var appearance: BarAppearance {
        get { BarAppearance(rawValue: appearanceRaw) ?? .dark }
        set { appearanceRaw = newValue.rawValue }
    }

    var material: PillMaterial {
        get { PillMaterial(rawValue: materialRaw) ?? .clearGlass }
        set { materialRaw = newValue.rawValue }
    }
    var strongWeight: FontWeight {
        get { FontWeight(rawValue: strongWeightRaw) ?? .bold }
        set { strongWeightRaw = newValue.rawValue }
    }
    var titleWeight: FontWeight {
        get { FontWeight(rawValue: titleWeightRaw) ?? .semibold }
        set { titleWeightRaw = newValue.rawValue }
    }
    var iconStyle: AppIconStyle {
        get { AppIconStyle(rawValue: iconStyleRaw) ?? .color }
        set { iconStyleRaw = newValue.rawValue }
    }
    var marqueeMode: MarqueeMode {
        get { MarqueeMode(rawValue: marqueeModeRaw) ?? .always }
        set { marqueeModeRaw = newValue.rawValue }
    }
}

extension BarAppearance {
    /// The AppKit appearance for the bar windows; `nil` follows the system.
    var nsAppearance: NSAppearance? {
        switch self {
        case .automatic: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }
}

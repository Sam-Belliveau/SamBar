import Foundation
import SwiftData

/// Every visual decision in the bar: surface, geometry, text, icons and
/// calendar title presentation. Pages other than Style hold behaviour only.
///
/// Geometry is deliberately three numbers: `spacing` outside pills, and
/// horizontal and vertical padding inside them. Everything else (height,
/// Rectangle's gaps) is derived from these by `BarMetrics`.
@Model
final class StyleSettings: SingletonModel {
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    // MARK: Appearance

    var placementRaw = PillPlacement.notch.rawValue
    var glassToneRaw = GlassTone.dark.rawValue
    /// Strength of the lit edge on the highlighted pills (the active desktop, an
    /// imminent event). 1 is the standard edge, 0 turns it off.
    var edgeHighlight = 1.0
    /// The edge on every other pill, as a fraction of the highlighted one's.
    var inactiveEdge = 0.5
    /// Points of blur in the glass, up to AppKit's 5.
    var glassBlur = 1.0
    /// How strongly, and how far in from the edge, glass bends what is behind
    /// it: 1 is AppKit's own, 0 none.
    var glassRefraction = 1.0
    /// Corner radius as a fraction of half the pill height: 1 is a full capsule.
    var cornerRoundness = 1.0

    // MARK: Layout

    /// Space around every pill: between pills, to the screen's side edges, to the
    /// bottom edge when floating, and between Rectangle's windows and the bar.
    var spacing = 8.0
    /// Space between floating pills and the bottom of the screen; half the
    /// spacing by default. Notch pills sit on the screen edge.
    var bottomGap = 4.0
    /// Space beside content in a pill: at its sides, beside labels and titles,
    /// and between app icons.
    @Attribute(originalName: "padding") var horizontalPadding = 6.0
    /// Space above content in a pill.
    var verticalPadding = 6.0

    // MARK: Text

    var fontFamily = ""
    /// Desktop labels. 13 pt semibold over 13 pt regular matches macOS notifications.
    var fontSize = 13.0
    /// Event titles and times, sized separately so the calendar needn't grow with the labels.
    var calendarFontSize = 13.0
    /// Desktop labels and event times.
    var strongWeightRaw = FontWeight.semibold.rawValue
    /// Event titles.
    var titleWeightRaw = FontWeight.regular.rawValue
    /// Let the glass pick legible text colors for whatever is behind it.
    var usesAutomaticTextColor = true
    var primaryTextHex = "#F5F5F5FF"
    var secondaryTextHex = "#D0D0D0F0"

    // MARK: Icons

    /// Edge length of app icons' artwork, in points, independent of the font size.
    var iconSize = 24.0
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
    var badgeHex = "#FF453AFF"
    var animationDuration = 0.3
    /// How much a pill grows under the pointer, as a fraction of its size.
    var hoverGrowth = 0.05
    /// How much an app icon grows under the pointer, as a fraction of its size.
    var iconHoverGrowth = 0.12

    init() {}
}

extension StyleSettings {
    /// Desktop labels.
    var labelFont: FontSpec {
        FontSpec(family: fontFamily, size: fontSize, weight: strongWeight)
    }

    var eventTitleFont: FontSpec {
        FontSpec(family: fontFamily, size: calendarFontSize, weight: titleWeight)
    }

    /// Event times and the calendar's message pills ("+3").
    var eventTimeFont: FontSpec {
        FontSpec(family: fontFamily, size: calendarFontSize, weight: strongWeight)
    }

    var barFonts: [FontSpec] { [labelFont, eventTitleFont, eventTimeFont] }
}

/// Typed access to options stored as raw strings. Persisting the raw value
/// (instead of the enum) lets schema migrations add options safely: a missing
/// or unrecognised value reads as the default rather than failing to decode.
extension StyleSettings {
    var placement: PillPlacement {
        get { PillPlacement(rawValue: placementRaw) ?? .notch }
        set { placementRaw = newValue.rawValue }
    }
    var glassTone: GlassTone {
        get { GlassTone(rawValue: glassToneRaw) ?? .dark }
        set { glassToneRaw = newValue.rawValue }
    }

    /// The glass settings to draw with; a settings preview may override some.
    func glassOptions(_ override: PillStyleOverride = PillStyleOverride()) -> GlassOptions {
        let refraction = override.refraction ?? glassRefraction
        return GlassOptions(
            refraction: refraction,
            // Stronger refraction also reaches a little further in; weaker just bends less.
            reach: 1 + max(refraction - 1, 0) / 2,
            tuning: (override.tone ?? glassTone).tuning(blur: override.blur ?? glassBlur)
        )
    }

    var strongWeight: FontWeight {
        get { FontWeight(rawValue: strongWeightRaw) ?? .semibold }
        set { strongWeightRaw = newValue.rawValue }
    }
    var titleWeight: FontWeight {
        get { FontWeight(rawValue: titleWeightRaw) ?? .regular }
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

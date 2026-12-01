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
    var materialRaw = PillMaterial.clearGlass.rawValue
    /// Strength of the lit edge on the highlighted pills (the active desktop, an
    /// imminent event). 1 is the standard edge, 0 turns it off.
    var edgeHighlight = 1.0
    /// The edge on every other pill, as a fraction of the highlighted one's.
    var inactiveEdge = 0.25
    /// How strongly glass bends what is behind it, relative to AppKit's own
    /// amount, which is tuned for much larger surfaces than a bar's pills.
    var glassRefraction = 6.0
    /// How far in from the edge the glass bends what is behind it, relative to
    /// AppKit's own band, which on a pill covers only the outermost points.
    var glassRefractionReach = 1.5
    /// AppKit's private glass settings, set by hand (`GlassTuning`, as JSON).
    var glassTuningJSON = ""
    /// Corner radius as a fraction of half the pill height: 1 is a full capsule.
    var cornerRoundness = 0.7

    // MARK: Layout

    /// Space around every pill: between pills, to the screen's side edges, to the
    /// bottom edge when floating, and between Rectangle's windows and the bar.
    var spacing = 8.0
    /// Space beside content in a pill: at its sides, beside labels and titles,
    /// and between app icons.
    @Attribute(originalName: "padding") var horizontalPadding = 6.0
    /// Space above content in a pill (and below it when floating; notch pills
    /// sit on the bezel).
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
    var glassTuning: GlassTuning {
        get { (try? JSONDecoder().decode(GlassTuning.self, from: Data(glassTuningJSON.utf8))) ?? GlassTuning() }
        set {
            glassTuningJSON = newValue.isEmpty
                ? ""
                : (try? JSONEncoder().encode(newValue)).flatMap { String(data: $0, encoding: .utf8) } ?? ""
        }
    }

    func glassOptions(refraction override: Double? = nil) -> GlassOptions {
        GlassOptions(refraction: override ?? glassRefraction, reach: glassRefractionReach, tuning: glassTuning)
    }

    var material: PillMaterial {
        get { PillMaterial(rawValue: materialRaw) ?? .clearGlass }
        set { materialRaw = newValue.rawValue }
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

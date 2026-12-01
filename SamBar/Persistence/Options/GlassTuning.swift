import Foundation

/// The kinds of AppKit glass a pill is built from (see `LayeredGlass`).
enum GlassLayerKind: String, CaseIterable, Sendable {
    /// Regular Liquid Glass: the body of Liquid Glass pills.
    case base
    /// The clear glass variant with a fine bright edge, on its own: Clear Glass
    /// bodies and headers.
    case clear
    /// The same clear variant laid over regular glass, for its bright rim.
    case rim
}

/// Values for AppKit's private glass filter inputs, overriding its own; anything
/// not set keeps AppKit's value. Keyed by layer kind, then `"filter.input"`.
struct GlassTuning: Equatable, Sendable {
    private var values: [GlassLayerKind: [String: Double]] = [:]
    /// The bright edge layer's opacity over Liquid Glass.
    var edgeOpacity: Double?

    func overrides(for kind: GlassLayerKind) -> [String: Double] {
        values[kind] ?? [:]
    }

    subscript(kind: GlassLayerKind, key: String) -> Double? {
        get { values[kind]?[key] }
        set {
            values[kind, default: [:]][key] = newValue
            if values[kind]?.isEmpty == true { values[kind] = nil }
        }
    }
}

/// How much glass blurs and tones what is behind it. AppKit's glass is tuned
/// for large surfaces over the desktop; on small pills over busy windows it
/// lets so much detail through that labels get hard to read. Each step blurs
/// more and evens out the brightness more, while refraction keeps bending what
/// is behind the glass at its edges.
enum GlassFrost: String, Codable, CaseIterable, Identifiable, Sendable {
    /// AppKit's own glass.
    case clear
    case light
    case medium
    case heavy

    var id: Self { self }
    var title: String {
        switch self {
        case .clear: "Clear"
        case .light: "Light"
        case .medium: "Medium"
        case .heavy: "Heavy"
        }
    }

    var recipe: FrostRecipe? {
        switch self {
        case .clear: nil
        case .light: FrostRecipe(blur: 4, saturation: 1.2, white: 0.9, black: 0.2, highlight: 0.7)
        case .medium: FrostRecipe(blur: 10, saturation: 1.3, white: 0.8, black: 0.15, highlight: 0.8)
        case .heavy: FrostRecipe(blur: 20, saturation: 1.4, white: 0.7, black: 0.1, highlight: 0.9)
        }
    }

    var tuning: GlassTuning { recipe?.tuning ?? GlassTuning() }
}

/// What a frost does to the glass's `glassBackground` filter.
///
/// It frosts the glass's face but leaves its rim alone, since the rim is what
/// gives glass its shape: the regular glass keeps AppKit's lighter blur near
/// the edge, where the refraction shows, and the bright rim laid over it is
/// left untouched and shown at full strength.
struct FrostRecipe: Hashable, Sendable {
    /// Points of blur.
    var blur: Double
    /// Colour saturation of what shows through; above 1 keeps colours lively under blur.
    var saturation: Double
    /// The tone range what shows through is mapped into: bright areas come
    /// down to `white`, dark ones up to `black`, so text has an even ground.
    var white: Double
    var black: Double
    /// Strength of the light caught along the rim; AppKit's is 0.5.
    var highlight: Double

    private static let filter = "glassBackground"

    var tuning: GlassTuning {
        var tuning = GlassTuning()
        for kind in [GlassLayerKind.base, .clear] {
            func set(_ input: String, _ value: Double) {
                tuning[kind, "\(Self.filter).\(input)"] = value
            }
            set("inputBlurRadius", blur)
            // The clear variant doesn't blur at all unless its blur is turned up.
            if kind == .clear {
                for stop in 0...3 { set("inputBlurOpacity\(stop)", 1) }
            }
            set("inputFaceColorMatrixSaturation", saturation)
            set("inputFaceColorMatrixWhite", white)
            set("inputFaceColorMatrixBlack", black)
            set("inputKeyFillHighlightAmount", highlight)
        }
        tuning.edgeOpacity = 1
        return tuning
    }
}

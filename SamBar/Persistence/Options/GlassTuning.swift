import Foundation

/// The two kinds of AppKit glass a pill is built from (see `LayeredGlass`).
enum GlassLayerKind: String, CaseIterable, Sendable {
    /// Regular Liquid Glass: the body of Liquid Glass pills.
    case base
    /// The clear glass variant with a fine bright edge: Clear Glass bodies,
    /// headers, and the edge laid over Liquid Glass.
    case edge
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

    private struct Recipe {
        /// Points of blur.
        let blur: Double
        /// Colour saturation of what shows through; above 1 keeps colours lively under blur.
        let saturation: Double
        /// The tone range what shows through is mapped into: bright areas come
        /// down to `white`, dark ones up to `black`, so text has an even ground.
        let white: Double
        let black: Double
    }

    private var recipe: Recipe? {
        switch self {
        case .clear: nil
        case .light: Recipe(blur: 4, saturation: 1.2, white: 0.9, black: 0.2)
        case .medium: Recipe(blur: 10, saturation: 1.3, white: 0.8, black: 0.15)
        case .heavy: Recipe(blur: 20, saturation: 1.4, white: 0.7, black: 0.1)
        }
    }

    private static let filter = "glassBackground"

    var tuning: GlassTuning {
        var tuning = GlassTuning()
        guard let recipe else { return tuning }
        for kind in GlassLayerKind.allCases {
            func set(_ input: String, _ value: Double) {
                tuning[kind, "\(Self.filter).\(input)"] = value
            }
            set("inputBlurRadius", recipe.blur)
            // Blur everywhere, at full strength: AppKit fades it toward the edge,
            // and the edge variant doesn't blur at all.
            for stop in 0...3 {
                set("inputBlurOpacity\(stop)", 1)
                set("inputBlurDistance\(stop)", 0)
            }
            set("inputFaceColorMatrixSaturation", recipe.saturation)
            set("inputFaceColorMatrixWhite", recipe.white)
            set("inputFaceColorMatrixBlack", recipe.black)
        }
        return tuning
    }
}

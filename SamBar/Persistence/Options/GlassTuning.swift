import Foundation

/// The two kinds of AppKit glass a pill is built from (see `LayeredGlass`).
enum GlassLayerKind: String, CaseIterable, Codable, Identifiable, Sendable {
    /// Regular Liquid Glass: the body of Liquid Glass pills.
    case base
    /// The clear glass variant with a fine bright edge: Clear Glass bodies,
    /// headers, and the edge laid over Liquid Glass.
    case edge

    var id: Self { self }
    var title: String {
        switch self {
        case .base: "Liquid Glass"
        case .edge: "Clear Glass & Edge"
        }
    }
}

/// A private `NSGlassEffectView` property that can be overridden.
struct GlassViewProperty: Identifiable, Hashable, Sendable {
    enum Kind: Sendable {
        /// On or off.
        case flag
        /// A small whole number: one of several states.
        case level
    }

    let key: String
    let kind: Kind

    var id: String { key }
    var title: String { GlassNames.title(key) }

    /// Every one that changes how glass looks. The variant is left out: it is
    /// what makes a layer one kind or the other.
    static let all: [Self] = [
        Self(key: "_subduedState", kind: .level),
        Self(key: "_scrimState", kind: .level),
        Self(key: "_contentLensing", kind: .level),
        Self(key: "_adaptiveAppearance", kind: .level),
        Self(key: "_interactionState", kind: .level),
        Self(key: "_useReducedShadowRadius", kind: .flag),
        Self(key: "_inverseMeshed", kind: .flag),
        Self(key: "_tintOpacityReduced", kind: .flag),
    ]
}

/// Values set by hand for AppKit's private glass settings, overriding its own.
/// Anything not set here keeps AppKit's value.
///
/// Values are keyed by layer kind, then by `"filter.input"` for an input of one
/// of the glass's Core Animation filters, or `"@property"` for a property of
/// the glass view itself.
struct GlassTuning: Codable, Equatable, Sendable {
    private var values: [String: [String: Double]] = [:]
    private var tints: [String: String] = [:]
    /// The bright edge layer's opacity over Liquid Glass.
    var edgeOpacity: Double?

    init() {}

    static func propertyKey(_ property: GlassViewProperty) -> String { "@" + property.key }

    func overrides(for kind: GlassLayerKind) -> [String: Double] {
        values[kind.rawValue] ?? [:]
    }

    subscript(kind: GlassLayerKind, key: String) -> Double? {
        get { values[kind.rawValue]?[key] }
        set {
            values[kind.rawValue, default: [:]][key] = newValue
            if values[kind.rawValue]?.isEmpty == true { values[kind.rawValue] = nil }
        }
    }

    /// A color laid into the glass, as `#RRGGBBAA`; nil for none.
    func tint(for kind: GlassLayerKind) -> String? { tints[kind.rawValue] }

    mutating func setTint(_ hex: String?, for kind: GlassLayerKind) {
        tints[kind.rawValue] = hex
    }

    var isEmpty: Bool { self == Self() }
}

/// Readable names for AppKit's private keys: `inputInnerRefractionAmount`
/// becomes "Inner Refraction Amount", `_subduedState` "Subdued State".
enum GlassNames {
    static func title(_ key: String) -> String {
        var name = Substring(key.drop { $0 == "_" })
        if name.hasPrefix("input") { name = name.dropFirst("input".count) }
        let characters = Array(name)
        var words: [String] = []
        var word = ""
        for (index, character) in characters.enumerated() {
            let previous = index > 0 ? characters[index - 1] : nil
            let next = index + 1 < characters.count ? characters[index + 1] : nil
            // A capital starts a word after a lowercase letter, or ends an
            // acronym when a lowercase letter follows ("SDRHolding"); so does
            // a number after a letter ("Opacity0").
            let startsWord = character.isUppercase && (
                previous?.isLowercase == true || (previous?.isUppercase == true && next?.isLowercase == true)
            ) || (character.isNumber && previous?.isLetter == true)
            if startsWord, !word.isEmpty {
                words.append(word)
                word = ""
            }
            word.append(character)
        }
        if !word.isEmpty { words.append(word) }
        return words.map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ")
    }
}

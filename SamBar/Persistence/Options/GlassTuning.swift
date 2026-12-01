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

/// The glass's tone: how bright what shows through it is.
enum GlassTone: String, Codable, CaseIterable, Identifiable, Sendable {
    /// AppKit's own Liquid Glass.
    case light
    /// Glass that darkens what shows through, so white text reads over bright windows.
    case dark

    var id: Self { self }
    var title: String {
        switch self {
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    /// AppKit's blur, in points, for regular glass.
    static let appKitBlur = 5.0

    private static let filter = "glassBackground"

    /// The glass body's settings for this tone and `blur` points of blur.
    /// Light with AppKit's blur is AppKit's glass unchanged. Only the body's
    /// glass changes: its bright rim and the header glass keep AppKit's look.
    func tuning(blur: Double) -> GlassTuning {
        var tuning = GlassTuning()
        func set(_ input: String, _ value: Double) {
            tuning[.base, "\(Self.filter).\(input)"] = value
        }
        if blur != Self.appKitBlur {
            set("inputBlurRadius", blur)
        }
        if self == .dark {
            // Bright areas behind come down to `White`, dark ones up to `Black`.
            set("inputFaceColorMatrixWhite", 0.7)
            set("inputFaceColorMatrixBlack", 0.1)
        }
        return tuning
    }
}

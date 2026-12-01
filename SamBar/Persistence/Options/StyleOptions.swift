/// Where pills sit relative to the bottom of the screen.
enum PillPlacement: String, Codable, CaseIterable, Identifiable, Sendable {
    /// Flush with the screen edge, rounded on top only, like a notch growing upward.
    case notch
    /// Fully rounded and lifted off the screen edge.
    case floating

    var id: Self { self }
    var title: String {
        switch self {
        case .notch: "Notch"
        case .floating: "Floating"
        }
    }
}

/// The surface each pill is drawn with — all system materials.
enum PillMaterial: String, Codable, CaseIterable, Identifiable, Sendable {
    case glass
    case clearGlass
    case ultraThin
    case thin
    /// A behind-window blur kept in its active state, like the Dock's.
    case vibrant
    case solid

    var id: Self { self }
    var title: String {
        switch self {
        case .glass: "Liquid Glass"
        case .clearGlass: "Clear Glass"
        case .ultraThin: "Ultra Thin"
        case .thin: "Thin"
        case .vibrant: "Vibrant"
        case .solid: "Solid"
        }
    }
}

/// Whether the bar's glass and text render light or dark.
enum BarAppearance: String, Codable, CaseIterable, Identifiable, Sendable {
    case automatic
    case light
    case dark

    var id: Self { self }
    var title: String {
        switch self {
        case .automatic: "Match System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }
}

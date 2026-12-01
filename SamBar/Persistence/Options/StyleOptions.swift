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

/// The surface each pill is drawn with. The bar is a functional layer above
/// content, which Apple's guidelines reserve Liquid Glass for.
enum PillMaterial: String, Codable, CaseIterable, Identifiable, Sendable {
    case glass
    /// Highly translucent glass, for busy wallpapers; dimmed for legibility.
    case clearGlass
    case solid

    var id: Self { self }
    var title: String {
        switch self {
        case .glass: "Liquid Glass"
        case .clearGlass: "Clear Glass"
        case .solid: "Solid"
        }
    }
}

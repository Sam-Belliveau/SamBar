/// Where pills sit relative to the bottom of the screen.
enum PillPlacement: String, Codable, CaseIterable, Identifiable, Sendable {
    /// Flush with the screen edge, rounded on top only, like a notch growing upward.
    case notch
    /// Fully rounded and lifted off the screen edge.
    case floating

    var id: Self { self }
    var title: String {
        switch self {
        case .notch: "Notch (from bottom edge)"
        case .floating: "Floating"
        }
    }
}

/// The surface each pill is drawn with.
enum PillMaterial: String, Codable, CaseIterable, Identifiable, Sendable {
    case glass
    case clearGlass
    case frosted
    case solid

    var id: Self { self }
    var title: String {
        switch self {
        case .glass: "Liquid Glass"
        case .clearGlass: "Clear Liquid Glass"
        case .frosted: "Frosted Blur"
        case .solid: "Solid Color"
        }
    }
}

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

/// What pill bodies are made of. Headers (a desktop's label, an event's time)
/// are always darker clear glass, so they stand apart from either.
enum PillMaterial: String, Codable, CaseIterable, Identifiable, Sendable {
    case glass
    /// Highly translucent glass, for busy wallpapers; dimmed for legibility.
    case clearGlass

    var id: Self { self }
    var title: String {
        switch self {
        case .glass: "Liquid Glass"
        case .clearGlass: "Clear Glass"
        }
    }

    var glassKind: LayeredGlass.Kind {
        switch self {
        case .glass: .regular
        case .clearGlass: .clear
        }
    }
}

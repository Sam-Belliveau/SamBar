import SwiftUI

/// Lets a settings preview draw real pills with a placement or glass other
/// than the saved one, without touching the saved settings.
struct PillStyleOverride: Sendable {
    var placement: PillPlacement?
    var tone: GlassTone?
    var blur: Double?
    var refraction: Double?
    /// Previews draw their own backdrop, which their glass must sample.
    var samplesWindowContent = false
}

extension EnvironmentValues {
    @Entry var pillStyleOverride = PillStyleOverride()
}

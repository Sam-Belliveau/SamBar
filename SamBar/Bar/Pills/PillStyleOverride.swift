import SwiftUI

/// Lets a settings preview draw real pills with a placement or glass other
/// than the saved one, without touching the saved settings.
struct PillStyleOverride: Sendable {
    var placement: PillPlacement?
    var material: PillMaterial?
    var refraction: Double?
    var frost: GlassFrost?
    /// Every glass setting at once, for the Material Lab.
    var glass: GlassOptions?
    /// Previews draw their own backdrop, which their glass must sample.
    var samplesWindowContent = false
}

extension EnvironmentValues {
    @Entry var pillStyleOverride = PillStyleOverride()
}

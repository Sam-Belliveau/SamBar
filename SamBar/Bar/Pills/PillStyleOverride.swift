import SwiftUI

/// Lets a settings preview draw real pills with a placement or material other
/// than the saved one, without touching the saved settings.
struct PillStyleOverride: Sendable {
    var placement: PillPlacement?
    var material: PillMaterial?
    /// Previews draw their own backdrop, which their glass must sample.
    var samplesWindowContent = false
}

extension EnvironmentValues {
    @Entry var pillStyleOverride = PillStyleOverride()
}

import SwiftUI

/// Lets a settings preview draw real pills with a placement or material other
/// than the saved one, without touching the saved settings.
struct PillStyleOverride: Sendable {
    var placement: PillPlacement?
    var material: PillMaterial?
}

extension EnvironmentValues {
    @Entry var pillStyleOverride = PillStyleOverride()
}

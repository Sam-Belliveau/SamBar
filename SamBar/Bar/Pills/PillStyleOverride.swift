import SwiftUI

/// Lets a settings preview draw real pills with a placement other than the
/// saved one, so each option can be shown as it would look.
struct PillStyleOverride: Sendable {
    var placement: PillPlacement?
}

extension EnvironmentValues {
    @Entry var pillStyleOverride = PillStyleOverride()
}

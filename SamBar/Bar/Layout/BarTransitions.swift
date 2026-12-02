import SwiftUI

/// The bar's insert/remove transitions, named after what they mean, so things
/// enter and leave in the direction they are moving.
@MainActor
enum BarTransitions {
    /// Icons revealed by expanding a desktop slide out from behind the one before them.
    static var revealedIcon: some Transition {
        MoveTransition(edge: .leading).combined(with: OpacityTransition())
    }

    /// Events arrive from the right (time moves right to left across the strip)
    /// and leave to the left when they end.
    static var event: some Transition {
        AsymmetricTransition(
            insertion: MoveTransition(edge: .trailing).combined(with: OpacityTransition()),
            removal: MoveTransition(edge: .leading).combined(with: OpacityTransition())
        )
    }

    /// Anything that grows under the pointer (pills, app icons): quick, with a
    /// little overshoot so it feels springy.
    static let hoverSpring = Animation.bouncy(duration: 0.3, extraBounce: 0.15)

    /// Desktops and messages that appear or disappear in place.
    static var fade: some Transition {
        OpacityTransition()
    }
}

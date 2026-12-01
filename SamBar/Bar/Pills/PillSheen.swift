import SwiftUI

/// The lit edge on a pill: a thin, even line of light. Glass lights its own
/// edge from what is behind it, so over the dark bottom of a screen it goes
/// dark and the pill looks flat; this keeps it lit. It also marks state:
/// highlighted pills (the active desktop, an imminent event) get a brighter
/// edge. Notch pills stop at the screen edge, so their edge runs up the sides
/// and over the top only.
struct PillSheen: View {
    let shape: PillShape
    let isNotch: Bool
    /// 1 is the standard edge.
    let strength: Double

    var body: some View {
        shape
            .strokeBorder(.white.opacity(min(0.3 * strength, 1)), lineWidth: 1)
            .mask {
                VStack(spacing: 0) {
                    Rectangle()
                    Color.clear.frame(height: isNotch ? 1 : 0)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

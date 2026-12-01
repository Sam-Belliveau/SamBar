import SwiftUI

/// The light on a pill: a soft glow from the top and a lit edge, brightest along
/// the top. Glass lights its own edge from what is behind it, so over the dark
/// bottom of a screen it goes dark and the pill looks flat; this keeps it lit.
/// It also marks state: highlighted pills (the active desktop, an imminent
/// event) are lit more strongly. Notch pills stop at the screen edge, so their
/// edge runs up the sides and over the top only.
struct PillSheen: View {
    let shape: PillShape
    let isNotch: Bool
    /// 1 is the standard sheen.
    let strength: Double

    var body: some View {
        ZStack {
            shape.fill(LinearGradient(
                stops: [
                    .init(color: .white.opacity(0.16 * strength), location: 0),
                    .init(color: .white.opacity(0.03 * strength), location: 0.55),
                    .init(color: .clear, location: 1),
                ],
                startPoint: .top,
                endPoint: .bottom
            ))
            shape.strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: .white.opacity(min(0.7 * strength, 1)), location: 0),
                        .init(color: .white.opacity(0.18 * strength), location: 0.5),
                        .init(color: .white.opacity(0.32 * strength), location: 1),
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                ),
                lineWidth: 1
            )
            .mask {
                VStack(spacing: 0) {
                    Rectangle()
                    Color.clear.frame(height: isNotch ? 1 : 0)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

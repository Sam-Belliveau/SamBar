import SwiftUI

/// A mask that fades its view out over `length` points at the chosen edges.
/// Used wherever content runs past its frame: scrolling titles and the
/// desktops strip when an expanded desktop overflows it.
struct EdgeFadeMask: View {
    let leading: Bool
    let trailing: Bool
    var length: CGFloat = 12

    var body: some View {
        GeometryReader { proxy in
            let fraction = min(length / max(proxy.size.width, 1), 0.5)
            LinearGradient(
                stops: [
                    // Opacity rather than .clear, so a fade toggled inside an animation animates too.
                    .init(color: .black.opacity(leading ? 0 : 1), location: 0),
                    .init(color: .black, location: fraction),
                    .init(color: .black, location: 1 - fraction),
                    .init(color: .black.opacity(trailing ? 0 : 1), location: 1),
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
}

import SwiftUI

/// The lit edge on a pill: a thin, even line of light around the pill and
/// around each header pill inside it. Glass lights its own edge from what is
/// behind it, so over the dark bottom of a screen it goes dark and the pill
/// looks flat; this keeps it lit. Highlighted pills (the active desktop, an
/// imminent event) get the full edge, others a fraction of it.
///
/// The lines are drawn together and faded as one, so where a header's edge
/// runs along the pill's own edge it isn't drawn twice as bright. Notch pills
/// stop at the screen edge, so their edges run up the sides and over the top only.
struct PillSheen: View {
    let shape: PillShape
    let isNotch: Bool
    /// 1 is the standard edge.
    let strength: Double
    /// Header pills, in the pill's own coordinates.
    var headers: [CGRect] = []

    var body: some View {
        ZStack(alignment: .topLeading) {
            shape.strokeBorder(.white, lineWidth: 1)
            ForEach(headers.indices, id: \.self) { index in
                let frame = headers[index]
                shape.strokeBorder(.white, lineWidth: 1)
                    .frame(width: frame.width, height: frame.height)
                    .offset(x: frame.minX, y: frame.minY)
            }
        }
        .compositingGroup()
        .opacity(min(0.55 * strength, 1))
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

/// The bounds of header pills, so the pill around them can outline them too.
struct HeaderPillBoundsKey: PreferenceKey {
    static let defaultValue: [Anchor<CGRect>] = []

    static func reduce(value: inout [Anchor<CGRect>], nextValue: () -> [Anchor<CGRect>]) {
        value.append(contentsOf: nextValue())
    }
}

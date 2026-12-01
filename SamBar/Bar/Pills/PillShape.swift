import SwiftUI

/// The outline every pill shares. In notch placement only the top corners are
/// rounded, so the pill appears to grow up out of the bottom screen edge.
///
/// Insettable so borders can be drawn with `strokeBorder`: the pills are as tall
/// as the bar window, and a centred stroke would lose its top half to the window edge.
struct PillShape: InsettableShape {
    let placement: PillPlacement
    let cornerRadius: CGFloat
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let inner = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let radius = max(min(cornerRadius - insetAmount, inner.height / 2, inner.width / 2), 0)
        let bottom = placement == .notch ? 0 : radius
        let radii = RectangleCornerRadii(
            topLeading: radius,
            bottomLeading: bottom,
            bottomTrailing: bottom,
            topTrailing: radius
        )
        return UnevenRoundedRectangle(cornerRadii: radii, style: .continuous).path(in: inner)
    }

    func inset(by amount: CGFloat) -> Self {
        var copy = self
        copy.insetAmount += amount
        return copy
    }
}

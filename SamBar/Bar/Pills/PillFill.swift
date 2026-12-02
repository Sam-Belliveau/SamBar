import SwiftUI

/// The fill under a pill: one opaque color.
///
/// Pills used to be Liquid Glass, which made the WindowServer re-blur what was
/// behind every pill on every frame while desktops slid, so swipes stuttered.
/// An opaque fill costs it nothing to move. Headers add a 35% black layer so
/// they read as darker, recessed tabs. Shared with the settings previews, so
/// what they show is what the bar draws.
struct PillFill<FillShape: Shape>: ViewModifier {
    let isHeader: Bool
    let shape: FillShape

    @Environment(StyleSettings.self) private var style

    func body(content: Content) -> some View {
        content.background {
            ZStack {
                shape.fill(HexColor.color(style.fillHex))
                if isHeader {
                    shape.fill(.black.opacity(0.35))
                }
            }
        }
    }
}

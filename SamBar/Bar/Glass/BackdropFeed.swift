import CoreGraphics
import Observation
import SwiftUI

/// The latest picture of what is behind one bar (or one settings preview).
///
/// Each bar gets its own feed object, and only the glass layers read `image`,
/// so a new captured frame redraws the glass and nothing else.
@MainActor
@Observable
final class BackdropFeed {
    var image: CGImage?
    /// The area the image covers, in points, starting at the backdrop coordinate space's origin.
    var size: CGSize = .zero

    /// Views place themselves in this space to find their spot in `image`.
    nonisolated static let coordinateSpace = "SamBarBackdrop"
}

extension EnvironmentValues {
    @Entry var backdropFeed: BackdropFeed?
}

import Foundation
import SwiftData

/// Geometry and surfaces shared by every pill in the bar.
@Model
final class StyleSettings: SingletonModel {
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    // MARK: Surface

    var placement = PillPlacement.notch
    var material = PillMaterial.clearGlass
    var tintHex = "#00000099"
    var activeTintHex = "#000000B3"
    /// Draw the desktop label and event time as their own pill inside the outer one.
    var stacksInnerPills = true
    /// Fill of those inner pills.
    var innerTintHex = "#000000B3"

    // MARK: Geometry

    /// Space above the pill content (and below it, when floating). Together with
    /// the font and icon size this sets the bar's height; see `BarMetrics`.
    var verticalPadding = 3.0
    /// Corner radius as a fraction of half the pill height: 1 is a full capsule.
    var cornerRoundness = 0.8
    /// Distance from the left and right screen edges to the first and last pill.
    var edgePadding = 4.0
    /// Floating placement only: distance from the bottom screen edge.
    var floatingLift = 4.0
    /// Gap between neighbouring pills.
    var pillSpacing = 8.0
    /// Space between a pill's edge and its content.
    var pillPadding = 10.0
    /// Notch placement only: gap between the content and the bottom screen edge.
    /// The bottom of a display is usually black bezel, so content can sit low
    /// instead of being centred.
    var notchContentInset = 1.0

    // MARK: Advanced

    var borderWidth = 1.0
    var borderHex = "#FFFFFF24"
    var activeBorderHex = "#FFFFFFA6"
    var primaryTextHex = "#F0F0F0FF"
    var secondaryTextHex = "#C8C8C8F0"
    var animationDuration = 0.25

    init() {}
}

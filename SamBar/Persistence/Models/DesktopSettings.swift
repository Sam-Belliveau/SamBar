import Foundation
import SwiftData

/// How the desktops half of the bar is drawn.
@Model
final class DesktopSettings: SingletonModel {
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    // MARK: Label

    var labelStyle = DesktopLabelStyle.shortcut
    var fontFamily = ""
    var fontSize = 14.0
    var fontWeight = FontWeight.bold

    // MARK: App icons

    /// Icon edge length as a multiple of the font size, so icons scale with text.
    var iconScale = 1.2
    var iconSpacing = 4.0
    var iconStyle = AppIconStyle.color
    var iconOrder = AppIconOrder.recentlyUsed
    /// Icons shown before the rest collapse into "⋯" (which expands on hover).
    var collapsedIconCount = 4

    // MARK: Badges & visibility

    var showsVisitingBadge = true
    var visitingBadgeHex = "#FF453AFF"
    var showsEmptyDesktops = true

    init() {}
}

extension DesktopSettings {
    var labelFont: FontSpec {
        FontSpec(family: fontFamily, size: fontSize, weight: fontWeight)
    }

    var iconSize: Double {
        (fontSize * iconScale).rounded()
    }
}

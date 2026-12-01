import CoreGraphics
import SwiftUI

/// The bar's geometry, derived from `StyleSettings` rather than stored.
///
/// A pill is as tall as its tallest content (an icon or a line of text) plus
/// padding above and below; its corner radius is a fraction of that height; and
/// its side padding grows just enough to keep content clear of the rounded corners.
///
/// Notch pills use half the padding above the content and none below, since
/// they grow out of the bezel; floating pills use the full padding on all sides.
/// Changing the font size therefore resizes pills, windows and Rectangle's gaps
/// together, and no setting can make content clip.
struct BarMetrics: Equatable, Sendable {
    let isNotch: Bool
    /// Tallest content in any pill; shorter content is centred against it.
    let contentHeight: CGFloat
    /// `StyleSettings.padding`: at the sides, between items, and above and below floating content.
    let padding: CGFloat
    /// `StyleSettings.spacing`: around every pill.
    let spacing: CGFloat
    let cornerRadius: CGFloat
    let iconSize: CGFloat

    var topPadding: CGFloat { isNotch ? padding / 2 : padding }
    var bottomPadding: CGFloat { isNotch ? 0 : padding }
    var pillHeight: CGFloat { topPadding + contentHeight + bottomPadding }
    /// Floating pills sit `spacing` above the screen edge, like every other gap.
    var windowHeight: CGFloat { pillHeight + (isNotch ? 0 : spacing) }

    /// Space between a pill's side and its content: the padding, plus whatever
    /// the rounded corner needs so the content's corners stay inside the shape.
    var horizontalPadding: CGFloat {
        padding + Self.cornerClearance(radius: cornerRadius, verticalInset: topPadding)
    }

    static let placeholder = Self(
        isNotch: true, contentHeight: 17, padding: 3, spacing: 6, cornerRadius: 8, iconSize: 17
    )

    /// How far in from a side a box must start so its corner, `verticalInset`
    /// below the top edge, lies inside a corner arc of `radius`.
    static func cornerClearance(radius: CGFloat, verticalInset: CGFloat) -> CGFloat {
        guard radius > verticalInset else { return 0 }
        let rise = radius - verticalInset
        return radius - (radius * radius - rise * rise).squareRoot()
    }
}

extension BarMetrics {
    @MainActor
    init(style: StyleSettings) {
        let content = max(style.iconSize, style.strongFont.lineHeight, style.regularFont.lineHeight)
        let isNotch = style.placement == .notch
        let height = isNotch ? style.padding / 2 + content : style.padding * 2 + content
        self.init(
            isNotch: isNotch,
            contentHeight: content,
            padding: style.padding,
            spacing: style.spacing,
            cornerRadius: style.cornerRoundness.clamped(to: 0...1) * height / 2,
            iconSize: style.iconSize
        )
    }
}

extension EnvironmentValues {
    /// Set once per bar by `BarRootView`.
    @Entry var barMetrics = BarMetrics.placeholder
}

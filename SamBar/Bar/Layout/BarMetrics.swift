import CoreGraphics
import SwiftUI

/// The bar's geometry, derived from `StyleSettings` rather than stored.
///
/// One `padding` value separates content from every pill edge and from other
/// content: above it, at the sides, between icons, between label and icons.
/// Notch pills have none below, since they grow out of the bezel. A pill is as
/// tall as its tallest content plus that padding, and its corner radius is a
/// fraction of the height that never changes the padding.
/// Changing the font size therefore resizes pills, windows and Rectangle's gaps
/// together, and no setting can make content clip.
struct BarMetrics: Equatable, Sendable {
    let isNotch: Bool
    /// Tallest content in any pill; shorter content is centred against it.
    let contentHeight: CGFloat
    /// `StyleSettings.padding`: above, beside and between content (and below it when floating).
    let padding: CGFloat
    /// `StyleSettings.spacing`: around every pill.
    let spacing: CGFloat
    let cornerRadius: CGFloat
    let iconSize: CGFloat

    var topPadding: CGFloat { padding }
    var bottomPadding: CGFloat { isNotch ? 0 : padding }
    var pillHeight: CGFloat { topPadding + contentHeight + bottomPadding }
    /// Floating pills sit `spacing` above the screen edge, like every other gap.
    var windowHeight: CGFloat { pillHeight + (isNotch ? 0 : spacing) }

    static let placeholder = Self(
        isNotch: true, contentHeight: 17, padding: 3, spacing: 6, cornerRadius: 8, iconSize: 17
    )
}

extension BarMetrics {
    @MainActor
    init(style: StyleSettings) {
        let content = max(style.iconSize, style.strongFont.lineHeight, style.titleFont.lineHeight)
        let isNotch = style.placement == .notch
        let height = content + style.padding * (isNotch ? 1 : 2)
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

import CoreGraphics
import SwiftUI

/// The bar's geometry, derived from `StyleSettings` rather than stored.
///
/// Inside a pill, `horizontalPadding` separates content from the sides and from
/// other content (between icons, between a title and its time), and
/// `verticalPadding` sits above it — and below it when floating; notch pills grow
/// out of the bezel. A pill is as tall as its tallest content plus that padding,
/// and its corner radius is a fraction of the height that never changes padding.
/// Changing the font size therefore resizes pills, windows and Rectangle's gaps
/// together, and no setting can make content clip.
///
/// Text is treated like an icon: its capitals are grown equally in every
/// direction until they are as tall as the band, and the normal padding goes
/// around that. `textInset` is the amount each side grows.
struct BarMetrics: Equatable, Sendable {
    let isNotch: Bool
    /// Tallest content in any pill; shorter content is centred against it.
    let contentHeight: CGFloat
    /// Beside and between content.
    let horizontalPadding: CGFloat
    /// Above content, and below it when floating.
    let verticalPadding: CGFloat
    /// `StyleSettings.spacing`: around every pill.
    let spacing: CGFloat
    let cornerRadius: CGFloat
    let iconSize: CGFloat
    /// Extra space beside text: half the band's height not covered by capitals.
    let textInset: CGFloat

    var topPadding: CGFloat { verticalPadding }
    var bottomPadding: CGFloat { isNotch ? 0 : verticalPadding }
    var pillHeight: CGFloat { topPadding + contentHeight + bottomPadding }
    /// Floating pills sit `spacing` above the screen edge, like every other gap.
    var windowHeight: CGFloat { pillHeight + (isNotch ? 0 : spacing) }

    static let placeholder = Self(
        isNotch: true,
        contentHeight: 17,
        horizontalPadding: 6,
        verticalPadding: 3,
        spacing: 6,
        cornerRadius: 8,
        iconSize: 17,
        textInset: 3
    )
}

extension BarMetrics {
    @MainActor
    init(style: StyleSettings, placement: PillPlacement? = nil) {
        let content = max(style.iconSize, style.strongFont.lineHeight, style.titleFont.lineHeight)
        let isNotch = (placement ?? style.placement) == .notch
        let height = content + style.verticalPadding * (isNotch ? 1 : 2)
        self.init(
            isNotch: isNotch,
            contentHeight: content,
            horizontalPadding: style.horizontalPadding,
            verticalPadding: style.verticalPadding,
            spacing: style.spacing,
            cornerRadius: style.cornerRoundness.clamped(to: 0...1) * height / 2,
            iconSize: style.iconSize,
            textInset: max(0, (content - style.strongFont.capHeight) / 2)
        )
    }
}

extension EnvironmentValues {
    /// Set once per bar by `BarRootView`.
    @Entry var barMetrics = BarMetrics.placeholder
}

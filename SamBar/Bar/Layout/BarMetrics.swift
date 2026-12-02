import CoreGraphics
import SwiftUI

/// The bar's geometry, derived from `StyleSettings` rather than stored.
///
/// Inside a pill, `horizontalPadding` separates content from the sides and from
/// other content (between icons, between a title and its time), and
/// `verticalPadding` sits above it — and below it when floating; notch pills
/// grow out of the bezel, with a hairline (`notchBottomInset`) so icons don't
/// touch it. A pill is as tall as its tallest content plus that padding,
/// and its corner radius is a fraction of the height that never changes padding.
/// Changing the font size therefore resizes pills, windows and Rectangle's gaps
/// together, and no setting can make content clip.
///
/// Icons and text are sized independently. Whatever is visually shorter than
/// the tallest of them — icons, or a font's capitals — is treated as if grown
/// equally in every direction to `visibleHeight`, and the normal padding goes
/// around that. `iconInset` and `textInset(for:)` are how much each side grows.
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
    /// Between floating pills and the bottom of the screen.
    let bottomGap: CGFloat
    let cornerRadius: CGFloat
    let iconSize: CGFloat
    /// Extra space beside each icon when the text is taller than the icons.
    let iconInset: CGFloat
    /// The height of the tallest visible content: icons or capital letters.
    let visibleHeight: CGFloat
    /// How much a pill grows under the pointer, as a fraction of its size.
    var hoverGrowth: CGFloat = 0

    var topPadding: CGFloat { verticalPadding }
    var bottomPadding: CGFloat { isNotch ? Self.notchBottomInset : verticalPadding }
    var pillHeight: CGFloat { topPadding + contentHeight + bottomPadding }
    var windowHeight: CGFloat { pillHeight + (isNotch ? 0 : bottomGap) }
    /// Clear space above the pills so a hovered pill can grow without clipping.
    /// It is not part of `windowHeight`, so windows never avoid it.
    var hoverHeadroom: CGFloat { (pillHeight * hoverGrowth).rounded(.up) }
    var panelHeight: CGFloat { windowHeight + hoverHeadroom }

    /// Space below content in notch pills.
    static let notchBottomInset: CGFloat = 1

    static let placeholder = Self(
        isNotch: true,
        contentHeight: 17,
        horizontalPadding: 6,
        verticalPadding: 3,
        spacing: 6,
        bottomGap: 3,
        cornerRadius: 8,
        iconSize: 17,
        iconInset: 0,
        visibleHeight: 17
    )
}

extension BarMetrics {
    @MainActor
    init(style: StyleSettings, placement: PillPlacement? = nil) {
        let icon = CGFloat(style.iconSize)
        let content = max(icon, style.barFonts.map(\.lineHeight).max() ?? 0)
        let visible = max(icon, style.barFonts.map(\.capHeight).max() ?? 0)
        let isNotch = (placement ?? style.placement) == .notch
        let height = content + style.verticalPadding + (isNotch ? Self.notchBottomInset : style.verticalPadding)
        self.init(
            isNotch: isNotch,
            contentHeight: content,
            horizontalPadding: style.horizontalPadding,
            verticalPadding: style.verticalPadding,
            spacing: style.spacing,
            bottomGap: style.bottomGap,
            cornerRadius: style.cornerRoundness.clamped(to: 0...1) * height / 2,
            iconSize: style.iconSize,
            iconInset: (visible - style.iconSize) / 2,
            visibleHeight: visible,
            hoverGrowth: CGFloat(style.hoverGrowth.clamped(to: 0...0.2))
        )
    }
}

extension BarMetrics {
    /// Extra space beside text in `font`: how far its capitals grow to reach `visibleHeight`.
    func textInset(for font: FontSpec) -> CGFloat {
        max(0, (visibleHeight - font.capHeight) / 2)
    }
}

extension EnvironmentValues {
    /// Set once per bar by `BarRootView`.
    @Entry var barMetrics = BarMetrics.placeholder
}

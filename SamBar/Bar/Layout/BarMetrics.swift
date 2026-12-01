import CoreGraphics
import SwiftUI

/// The bar's geometry, derived from settings rather than stored: the pill is as
/// tall as its tallest content (icons or a line of text) plus padding, and its
/// corner radius is a fraction of its height. Changing the font size therefore
/// resizes the whole bar, the windows, and Rectangle's gaps together.
struct BarMetrics: Equatable, Sendable {
    /// Tallest content in any pill; shorter content is centred against it.
    let contentHeight: CGFloat
    /// Space under the content: the notch inset, or the vertical padding when floating.
    let bottomPadding: CGFloat
    let topPadding: CGFloat
    let cornerRadius: CGFloat
    /// Floating placement's gap below the pills.
    let lift: CGFloat

    var pillHeight: CGFloat { topPadding + contentHeight + bottomPadding }
    var windowHeight: CGFloat { pillHeight + lift }

    static let placeholder = Self(contentHeight: 17, bottomPadding: 1, topPadding: 3, cornerRadius: 8, lift: 0)
}

extension BarMetrics {
    @MainActor
    init(style: StyleSettings, desktops: DesktopSettings, calendar: CalendarSettings) {
        let isNotch = style.placement == .notch
        let content = max(
            desktops.iconSize,
            desktops.labelFont.lineHeight,
            calendar.titleFont.lineHeight,
            calendar.timeFont.lineHeight
        )
        let top = style.verticalPadding
        let bottom = isNotch ? style.notchContentInset : style.verticalPadding
        self.init(
            contentHeight: content,
            bottomPadding: bottom,
            topPadding: top,
            cornerRadius: style.cornerRoundness.clamped(to: 0...1) * (top + content + bottom) / 2,
            lift: isNotch ? 0 : style.floatingLift
        )
    }

    @MainActor
    init(store: SettingsStore) {
        self.init(style: store.style, desktops: store.desktops, calendar: store.calendar)
    }
}

extension EnvironmentValues {
    /// Set once per bar by `BarRootView`.
    @Entry var barMetrics = BarMetrics.placeholder
}

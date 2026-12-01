import SwiftUI

/// The whole bar on one screen: desktops on the left, calendar on the right.
///
/// The two are separate regions: the desktops claim their collapsed width and
/// the calendar fits its events into whatever remains, so neither reflows when
/// the other animates.
struct BarRootView: View {
    let screen: ScreenDescriptor

    @Environment(DesktopsModel.self) private var desktops
    @Environment(StyleSettings.self) private var style
    @Environment(CalendarSettings.self) private var calendar

    var body: some View {
        let metrics = BarMetrics(style: style)
        let shown = desktops.snapshot.desktops(forDisplayUUID: screen.displayUUID, isMainScreen: screen.isMain)
        HStack(alignment: .bottom, spacing: metrics.spacing) {
            if desktops.snapshot.isAvailable {
                DesktopStrip(desktops: shown)
                    .layoutPriority(1)
            } else {
                MessagePill(text: "Desktops unavailable on this macOS") {}
            }
            if calendar.isEnabled {
                CalendarStrip()
            } else {
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, metrics.spacing)
        .padding(.bottom, metrics.isNotch ? 0 : metrics.spacing)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        // The window is exactly the captured strip, so glass finds its backdrop here.
        .coordinateSpace(.named(BackdropFeed.coordinateSpace))
        .environment(\.barMetrics, metrics)
        .barColorScheme()
        .animation(.smooth(duration: style.animationDuration), value: shown)
        .contextMenu { BarContextMenu() }
    }
}

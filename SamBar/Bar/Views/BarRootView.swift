import SwiftUI

/// The whole bar on one screen: desktops on the left, calendar on the right.
///
/// The two are separate regions: the desktops claim their collapsed width and
/// the calendar fits its events into whatever remains, so neither reflows when
/// the other animates.
///
/// While the screen shows a full-screen app the bar fades out but its window
/// stays put: re-ordering windows held in the sticky space can leave them drawn
/// but deaf to clicks. A fully transparent window lets clicks fall through.
struct BarRootView: View {
    let screen: ScreenDescriptor

    @Environment(DesktopsModel.self) private var desktops
    @Environment(StyleSettings.self) private var style
    @Environment(CalendarSettings.self) private var calendar
    @Environment(GeneralSettings.self) private var general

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
        .padding(.bottom, metrics.isNotch ? 0 : metrics.bottomGap)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .environment(\.barMetrics, metrics)
        .environment(\.barDisplayID, screen.displayID)
        .barColorScheme()
        .animation(.smooth(duration: style.animationDuration), value: shown)
        .barContextMenu {}
        .opacity(isHidden ? 0 : 1)
        .allowsHitTesting(!isHidden)
        .animation(.easeInOut(duration: style.animationDuration), value: isHidden)
    }

    private var isHidden: Bool {
        general.hidesInFullScreen
            && desktops.snapshot.showsFullScreenApp(forDisplayUUID: screen.displayUUID, isMainScreen: screen.isMain)
    }
}

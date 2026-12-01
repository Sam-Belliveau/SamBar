import SwiftUI

/// The whole bar on one screen: desktops on the left, calendar on the right.
struct BarRootView: View {
    let screen: ScreenDescriptor

    @Environment(DesktopsModel.self) private var desktops
    @Environment(StyleSettings.self) private var style
    @Environment(CalendarSettings.self) private var calendar
    @Environment(DesktopSettings.self) private var desktopSettings

    var body: some View {
        let shown = desktops.snapshot.desktops(forDisplayUUID: screen.displayUUID, isMainScreen: screen.isMain)
        GlassEffectContainer(spacing: style.pillSpacing) {
            HStack(alignment: .bottom, spacing: style.pillSpacing) {
                if desktops.snapshot.isAvailable {
                    DesktopStrip(desktops: shown)
                        .fixedSize()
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
        }
        .padding(.horizontal, style.edgePadding)
        .padding(.bottom, style.placement == .floating ? style.floatingLift : 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
        .environment(\.barMetrics, BarMetrics(style: style, desktops: desktopSettings, calendar: calendar))
        .animation(.smooth(duration: style.animationDuration), value: shown)
        .contextMenu { BarContextMenu() }
    }
}

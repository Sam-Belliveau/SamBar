import SwiftUI

/// One event: its title (scrolling if long) and when it is.
struct EventPill: View {
    let event: CalendarEvent
    let timeText: String
    let isImminent: Bool

    @Environment(CalendarSettings.self) private var settings
    @Environment(StyleSettings.self) private var style
    @Environment(\.barActions) private var actions

    var body: some View {
        content
            .onTapGesture { actions.openEvent(event) }
            .help("\(event.title)\n\(event.start.formatted(date: .abbreviated, time: .shortened))")
    }

    /// With stacked pills on, the time sits in its own inner pill at the right
    /// end, mirroring the desktop label on the left side of the bar.
    @ViewBuilder private var content: some View {
        if style.stacksInnerPills && !event.title.isEmpty {
            HStack(spacing: EventPillLayout.gap) {
                title
                time.innerPill(highlighted: isImminent)
            }
            .pill(highlighted: isImminent, padded: .leading)
        } else {
            HStack(spacing: EventPillLayout.gap) {
                title
                time
            }
            .pill(highlighted: isImminent)
        }
    }

    @ViewBuilder private var title: some View {
        if !event.title.isEmpty {
            MarqueeText(
                text: event.title,
                font: settings.titleFont,
                maxWidth: settings.maxTitleWidth,
                mode: settings.marqueeMode,
                speed: settings.marqueeSpeed,
                pause: settings.marqueePause
            )
            .foregroundStyle(HexColor.color(style.secondaryTextHex))
        }
    }

    private var time: some View {
        Text(timeText)
            .font(settings.timeFont.font)
            .foregroundStyle(HexColor.color(style.primaryTextHex))
            .fixedSize()
    }
}

/// A pill with a short message: "+3", "No Events", or a problem to fix.
struct MessagePill: View {
    let text: String
    let action: @MainActor () -> Void

    @Environment(CalendarSettings.self) private var settings
    @Environment(StyleSettings.self) private var style

    var body: some View {
        Text(text)
            .font(settings.timeFont.font)
            .foregroundStyle(HexColor.color(style.primaryTextHex))
            .fixedSize()
            .pill()
            .onTapGesture(perform: action)
    }
}

enum EventPillLayout {
    /// Space between an event's title and its time.
    static let gap: CGFloat = 6
}

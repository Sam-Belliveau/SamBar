import SwiftUI

/// One event: its title (as wide as its text, scrolling past a maximum), then when it is.
/// With stacked pills on, the time sits in its own inner pill at the right end,
/// mirroring the desktop label on the left side of the bar.
struct EventPill: View {
    let event: CalendarEvent
    let timeText: String
    let isImminent: Bool

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Environment(\.barActions) private var actions

    var body: some View {
        content
            .onTapGesture { actions.openEvent(event) }
            .help("\(event.title)\n\(event.start.formatted(date: .abbreviated, time: .shortened))")
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(event.title), \(timeText)")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { actions.openEvent(event) }
            .barContextMenu {
                Button("Open Event") { actions.openEvent(event) }
                Button("Open Calendar") { actions.openCalendar() }
            }
    }

    @ViewBuilder private var content: some View {
        let gap = metrics.horizontalPadding
        if style.stacksInnerPills {
            HStack(spacing: gap) {
                title.pillBand()
                time.innerPill(highlighted: isImminent)
            }
            .pill(highlighted: isImminent, padded: .leading)
        } else {
            HStack(spacing: gap) {
                title
                time
            }
            .pillBand()
            .pill(highlighted: isImminent)
        }
    }

    private var title: some View {
        MarqueeText(
            text: event.title,
            font: style.eventTitleFont,
            maxWidth: style.maxEventTitleWidth,
            mode: style.marqueeMode,
            speed: style.marqueeSpeed
        )
        .barText(.title, font: style.eventTitleFont)
    }

    private var time: some View {
        Text(timeText)
            .barText(.primary, font: style.eventTimeFont)
            .fixedSize()
            .contentTransition(.numericText(countsDown: true))
    }
}

/// A pill with a short message: "+3", "No Events", or a problem to fix.
struct MessagePill: View {
    let text: String
    let action: @MainActor () -> Void

    @Environment(StyleSettings.self) private var style

    var body: some View {
        Text(text)
            .barText(.primary, font: style.eventTimeFont)
            .fixedSize()
            .contentTransition(.numericText())
            .pillBand()
            .pill()
            .onTapGesture(perform: action)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { action() }
    }
}

import SwiftUI

/// Upcoming events, right-aligned, showing as many as fit beside the desktops.
/// Redraws every minute so relative times ("In 12m") stay current. Ended events
/// leave to the left and newly fitting ones arrive from the right.
struct CalendarStrip: View {
    @Environment(CalendarModel.self) private var model
    @Environment(CalendarSettings.self) private var settings
    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var barMetrics
    @Environment(\.barActions) private var actions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var availableWidth: CGFloat = 0

    /// The free width is measured on an empty, flexible view with the events on
    /// top. Measuring the events' own frame instead would never report less than
    /// the events already shown, so they could hold the bar wider than the screen.
    var body: some View {
        Color.clear
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { availableWidth = $0 }
            .overlay(alignment: .bottomTrailing) {
                TimelineView(.everyMinute) { context in
                    strip(now: context.date)
                }
            }
    }

    private func strip(now: Date) -> some View {
        let rows = rows(now: now)
        let metrics = metrics
        let visible = EventFitter.visibleCount(
            itemWidths: rows.map { metrics.eventWidth(title: $0.event.title, time: $0.time) },
            available: availableWidth,
            spacing: barMetrics.spacing,
            overflowWidth: metrics.countWidth
        )
        let shown = Array(rows.prefix(visible))
        return GlassEffectContainer(spacing: barMetrics.spacing / 2) {
            HStack(alignment: .bottom, spacing: barMetrics.spacing) {
                if rows.isEmpty {
                    emptyState.transition(BarTransitions.fade)
                }
                ForEach(shown) { row in
                    EventPill(event: row.event, timeText: row.time, isImminent: row.isImminent)
                        .transition(
                            reduceMotion ? AnyTransition(BarTransitions.fade) : AnyTransition(BarTransitions.event)
                        )
                }
                if rows.count > visible {
                    MessagePill(text: "+\(rows.count - visible)") { actions.openCalendar() }
                        .transition(BarTransitions.fade)
                }
            }
        }
        .animation(.smooth(duration: style.animationDuration), value: shown.map(\.id))
    }

    @ViewBuilder private var emptyState: some View {
        if let problem = model.feed.problems.first {
            MessagePill(text: problem.message) { actions.openSettings(.calendar) }
        } else {
            MessagePill(text: "No Events") { actions.openCalendar() }
        }
    }

    private struct Row: Identifiable {
        let event: CalendarEvent
        let time: String
        let isImminent: Bool
        var id: String { event.id + event.start.description }
    }

    private func rows(now: Date) -> [Row] {
        let formatter = EventTimeFormatter(
            style: settings.timeStyle,
            relativeWindow: TimeInterval(settings.relativeWindowMinutes * 60),
            uses24HourClock: settings.clockFormat.usesTwentyFourHours
        )
        let window = TimeInterval(settings.highlightMinutes * 60)
        return model.upcoming(at: now).map { event in
            Row(
                event: event,
                time: formatter.label(for: event, now: now),
                isImminent: EventTimeFormatter.isImminent(event, now: now, window: window)
            )
        }
    }

    private var metrics: EventPillMetrics {
        EventPillMetrics(
            titleFont: style.eventTitleFont,
            maxTitleWidth: style.maxEventTitleWidth,
            timeFont: style.eventTimeFont,
            sidePadding: barMetrics.horizontalPadding,
            stacksTime: style.stacksInnerPills,
            visibleHeight: barMetrics.visibleHeight
        )
    }
}

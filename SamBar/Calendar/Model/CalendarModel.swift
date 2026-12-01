import AppKit
import EventKit
import Observation

/// The main-thread mirror of the calendar feed, read by the bar and settings.
@MainActor
@Observable
final class CalendarModel {
    private(set) var feed = CalendarFeed.empty

    @ObservationIgnored let service = CalendarService()
    @ObservationIgnored private var tasks: [Task<Void, Never>] = []

    func start(settings: @escaping @MainActor () -> CalendarSettings) {
        tasks.append(Task { [weak self, service] in
            for await feed in service.feeds {
                self?.feed = feed
            }
        })
        tasks.append(ObservationTracking.track {
            CalendarQuery(settings())
        } onChange: { [service] query in
            Task { await service.update(query) }
        })
        refresh(on: .EKEventStoreChanged, center: .default)
        refresh(on: NSWorkspace.didWakeNotification, center: NSWorkspace.shared.notificationCenter)
    }

    func refresh() {
        Task { [service] in await service.refresh() }
    }

    /// Events that have not ended yet at `now`, for views that redraw every minute.
    func upcoming(at now: Date) -> [CalendarEvent] {
        feed.events.filter { !$0.hasEnded(at: now) }
    }

    private func refresh(on name: Notification.Name, center: NotificationCenter) {
        tasks.append(Task { [weak self] in
            for await _ in center.notifications(named: name).map({ _ in () }) {
                self?.refresh()
            }
        })
    }
}

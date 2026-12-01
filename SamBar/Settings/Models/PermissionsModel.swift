import EventKit
import Observation

/// Live status of the permissions SamBar uses, refreshed while settings are open
/// so granting one in System Settings shows up immediately.
@MainActor
@Observable
final class PermissionsModel {
    private(set) var hasAccessibility = AccessibilityPermission.isGranted
    private(set) var calendarStatus = EKEventStore.authorizationStatus(for: .event)
    private(set) var hasScreenCapture = ScreenCapturePermission.isGranted

    var hasCalendarAccess: Bool { calendarStatus == .fullAccess }

    func refresh() {
        hasAccessibility = AccessibilityPermission.isGranted
        calendarStatus = EKEventStore.authorizationStatus(for: .event)
        hasScreenCapture = ScreenCapturePermission.isGranted
    }

    func monitorWhileVisible() async {
        while !Task.isCancelled {
            refresh()
            try? await Task.sleep(for: .seconds(1))
        }
    }

    func requestCalendarAccess() async {
        _ = try? await EKEventStore().requestFullAccessToEvents()
        refresh()
    }
}

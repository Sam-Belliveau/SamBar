import AppKit
import OSLog

/// Turns clicks on the bar into desktop switches and window focus.
///
/// Switching uses the user's own Mission Control shortcut, exactly as if they
/// pressed it, so animations and Dock state stay consistent. No mouse movement
/// or Mission Control scripting is involved.
@MainActor
final class DesktopNavigator {
    private let model: DesktopsModel

    init(model: DesktopsModel) {
        self.model = model
    }

    /// Switches to `desktop`. Returns whether it became active.
    @discardableResult
    func show(_ desktop: Desktop) async -> Bool {
        guard !desktop.isActive else { return true }
        guard AccessibilityPermission.isGranted else {
            Logger.desktops.notice("Can't switch desktops without Accessibility access")
            AccessibilityPermission.request()
            return false
        }
        if let combo = model.shortcuts[desktop.number] {
            KeyComboPoster.post(combo)
        } else if let app = desktop.apps.max(by: { $0.recency < $1.recency }) {
            // No shortcut for this desktop: activating one of its apps moves there too.
            WindowFocuser.focus(pid: app.pid, windowID: app.windowIDs.first)
        } else {
            Logger.desktops.notice("Desktop \(desktop.number) has no shortcut and no apps to switch with")
            return false
        }
        return await waitUntilActive(desktop.id)
    }

    /// Brings the app's frontmost window on `desktop` forward, switching desktops first.
    func focus(_ app: DesktopApp, on desktop: Desktop) async {
        if !desktop.isActive {
            await show(desktop)
        }
        // Accessibility lists a desktop's windows a moment after the switch finishes.
        for attempt in 0..<4 {
            if WindowFocuser.focus(pid: app.pid, windowID: app.windowIDs.first) { return }
            try? await Task.sleep(for: .milliseconds(100 * (attempt + 1)))
        }
    }

    private func waitUntilActive(_ desktopID: Desktop.ID) async -> Bool {
        let deadline = ContinuousClock.now + .seconds(1.5)
        while ContinuousClock.now < deadline {
            await model.monitor.scan()
            if model.isActive(desktopID) { return true }
            try? await Task.sleep(for: .milliseconds(50))
        }
        return false
    }
}

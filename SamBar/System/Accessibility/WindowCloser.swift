import ApplicationServices
import OSLog

/// Closes one window the way its close button would, so the app can still ask
/// to save changes.
enum WindowCloser {
    /// Returns whether the window's close button was pressed.
    @discardableResult
    static func close(pid: pid_t, windowID: CGWindowID) -> Bool {
        guard AccessibilityPermission.isGranted else {
            Logger.desktops.notice("Can't close windows without Accessibility access")
            AccessibilityPermission.request()
            return false
        }
        guard let window = AXWindows.window(windowID, ownedBy: pid) else {
            Logger.desktops.notice("Couldn't find window \(windowID) to close")
            return false
        }
        var value: CFTypeRef?
        let status = unsafe AXUIElementCopyAttributeValue(window, kAXCloseButtonAttribute as CFString, &value)
        guard status == .success, let value, CFGetTypeID(value) == AXUIElementGetTypeID() else {
            Logger.desktops.notice("Window \(windowID) has no close button")
            return false
        }
        let button = unsafe unsafeDowncast(value, to: AXUIElement.self)
        let result = AXUIElementPerformAction(button, kAXPressAction as CFString)
        Logger.desktops.notice("Closed window \(windowID): \(result == .success ? "ok" : "failed \(result.rawValue)")")
        return result == .success
    }
}

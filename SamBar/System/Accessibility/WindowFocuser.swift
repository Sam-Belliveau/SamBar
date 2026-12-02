import AppKit
import ApplicationServices
import OSLog

/// Brings one specific window to the front through the Accessibility API.
///
/// Accessibility only lists windows on the *current* desktop, so callers switch
/// desktops first (see `DesktopNavigator`).
enum WindowFocuser {
    /// Makes the app frontmost and raises the window with `windowID`, if listed.
    /// Returns whether the exact window was found.
    @discardableResult
    static func focus(pid: pid_t, windowID: CGWindowID?) -> Bool {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetAttributeValue(app, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
        NSRunningApplication(processIdentifier: pid)?.activate()

        guard let windowID, let window = AXWindows.listedWindow(windowID, of: app) else { return false }
        AXUIElementSetAttributeValue(window, kAXMainAttribute as CFString, kCFBooleanTrue)
        AXUIElementPerformAction(window, kAXRaiseAction as CFString)
        return true
    }
}

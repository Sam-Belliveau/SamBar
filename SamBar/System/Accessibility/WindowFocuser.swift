import AppKit
import ApplicationServices
import OSLog

/// Brings one specific window to the front through the Accessibility API.
///
/// Accessibility only lists windows on the *current* desktop, so callers switch
/// desktops first (see `DesktopNavigator`).
enum WindowFocuser {
    private typealias GetWindowFunction = @convention(c) (AXUIElement, UnsafeMutablePointer<CGWindowID>) -> AXError

    /// `_AXUIElementGetWindow` maps an AX window to its CGWindowID. It is private
    /// but has been stable since 10.7; without it we fall back to the app's main window.
    private static let getWindowID: GetWindowFunction? = {
        let defaultHandle = unsafe UnsafeMutableRawPointer(bitPattern: -2)
        guard let pointer = unsafe dlsym(defaultHandle, "_AXUIElementGetWindow") else { return nil }
        return unsafe unsafeBitCast(pointer, to: GetWindowFunction.self)
    }()

    /// Makes the app frontmost and raises the window with `windowID`, if listed.
    /// Returns whether the exact window was found.
    @discardableResult
    static func focus(pid: pid_t, windowID: CGWindowID?) -> Bool {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetAttributeValue(app, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
        NSRunningApplication(processIdentifier: pid)?.activate()

        guard let windowID, let window = window(withID: windowID, in: app) else { return false }
        AXUIElementSetAttributeValue(window, kAXMainAttribute as CFString, kCFBooleanTrue)
        AXUIElementPerformAction(window, kAXRaiseAction as CFString)
        return true
    }

    private static func window(withID target: CGWindowID, in app: AXUIElement) -> AXUIElement? {
        var value: CFTypeRef?
        let status = unsafe AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value)
        guard status == .success, let windows = value as? [AXUIElement] else { return nil }
        guard let getWindowID = unsafe getWindowID else { return nil }
        return windows.first { window in
            var id: CGWindowID = 0
            return unsafe getWindowID(window, &id) == .success && id == target
        }
    }
}

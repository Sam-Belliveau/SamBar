import ApplicationServices
import CoreGraphics
import Foundation

/// Finds an app's windows through the Accessibility API by their CGWindowID.
enum AXWindows {
    private typealias GetWindowFunction = @convention(c) (AXUIElement, UnsafeMutablePointer<CGWindowID>) -> AXError
    private typealias CreateWithTokenFunction = @convention(c) (CFData) -> Unmanaged<AXUIElement>?

    /// `_AXUIElementGetWindow` maps an AX window to its CGWindowID. It is private
    /// but has been stable since 10.7.
    private static let getWindowID: GetWindowFunction? = unsafe symbol("_AXUIElementGetWindow")

    /// `_AXUIElementCreateWithRemoteToken` rebuilds an element from its token.
    /// An app's window list only covers the current desktop; elements for
    /// windows elsewhere can still be rebuilt from their tokens.
    private static let createWithToken: CreateWithTokenFunction? = unsafe symbol("_AXUIElementCreateWithRemoteToken")

    private static func symbol<Function>(_ name: String) -> Function? {
        let defaultHandle = unsafe UnsafeMutableRawPointer(bitPattern: -2)
        guard let pointer = unsafe dlsym(defaultHandle, name) else { return nil }
        return unsafe unsafeBitCast(pointer, to: Function.self)
    }

    /// The window with `id`, if the app lists it (only windows on the current desktop).
    static func listedWindow(_ id: CGWindowID, of app: AXUIElement) -> AXUIElement? {
        var value: CFTypeRef?
        let status = unsafe AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value)
        guard status == .success, let windows = value as? [AXUIElement] else { return nil }
        return windows.first { windowID(of: $0) == id }
    }

    /// The window with `id` on any desktop: the listed windows first, then the
    /// app's other elements, rebuilt from tokens (as window switchers do).
    static func window(_ id: CGWindowID, ownedBy pid: pid_t) -> AXUIElement? {
        if let window = listedWindow(id, of: AXUIElementCreateApplication(pid)) { return window }
        guard let createWithToken = unsafe createWithToken else { return nil }
        let deadline = ContinuousClock.now + .milliseconds(150)
        for element in UInt64(0)..<2000 where ContinuousClock.now < deadline {
            guard let candidate = unsafe createWithToken(token(pid: pid, element: element))?.takeRetainedValue(),
                  role(of: candidate) == kAXWindowRole,
                  windowID(of: candidate) == id
            else { continue }
            return candidate
        }
        return nil
    }

    static func windowID(of window: AXUIElement) -> CGWindowID? {
        guard let getWindowID = unsafe getWindowID else { return nil }
        var id: CGWindowID = 0
        return unsafe getWindowID(window, &id) == .success ? id : nil
    }

    private static func role(of element: AXUIElement) -> String? {
        var value: CFTypeRef?
        _ = unsafe AXUIElementCopyAttributeValue(element, kAXRoleAttribute as CFString, &value)
        return value as? String
    }

    /// A remote token: the pid, a zero, the 'coco' marker, then the element number.
    private static func token(pid: pid_t, element: UInt64) -> CFData {
        var data = Data(count: 20)
        unsafe data.withUnsafeMutableBytes { bytes in
            unsafe bytes.storeBytes(of: pid, toByteOffset: 0, as: Int32.self)
            unsafe bytes.storeBytes(of: 0, toByteOffset: 4, as: Int32.self)
            unsafe bytes.storeBytes(of: 0x636F_636F, toByteOffset: 8, as: Int32.self)
            unsafe bytes.storeBytes(of: element, toByteOffset: 12, as: UInt64.self)
        }
        return data as CFData
    }
}

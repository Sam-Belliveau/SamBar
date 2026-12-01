import AppKit
import CoreGraphics

/// Screen Recording access, needed only by SamBar Glass to see what is behind the bar.
enum ScreenCapturePermission {
    static var isGranted: Bool { CGPreflightScreenCaptureAccess() }

    /// Shows the system prompt the first time; afterwards opens System Settings.
    @MainActor
    static func request() {
        guard !CGRequestScreenCaptureAccess() else { return }
        let pane = "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
        if let url = URL(string: pane) {
            NSWorkspace.shared.open(url)
        }
    }
}

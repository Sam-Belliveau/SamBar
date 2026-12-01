import AppKit
import OSLog

/// The Dock owns Mission Control. launchd relaunches it immediately after it exits,
/// which is how it picks up changed desktop assignments.
enum DockProcess {
    @MainActor
    static func restart() {
        let docks = NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock")
        for dock in docks {
            kill(dock.processIdentifier, SIGTERM)
        }
        Logger.assignments.info("Restarted the Dock to apply desktop assignments")
    }
}

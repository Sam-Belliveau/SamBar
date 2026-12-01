import AppKit

/// A Sendable description of a running GUI app.
struct RunningApp: Sendable, Equatable {
    let pid: pid_t
    let bundleID: String
    let name: String
    let bundleURL: URL?

    init(pid: pid_t, bundleID: String, name: String, bundleURL: URL?) {
        self.pid = pid
        self.bundleID = bundleID
        self.name = name
        self.bundleURL = bundleURL
    }

    /// Only apps that show in the Dock; agents and daemons own no desktop windows worth showing.
    init?(_ app: NSRunningApplication) {
        guard app.activationPolicy == .regular, !app.isTerminated else { return nil }
        pid = app.processIdentifier
        bundleID = app.bundleIdentifier ?? ""
        name = app.localizedName ?? app.bundleURL?.deletingPathExtension().lastPathComponent ?? "App"
        bundleURL = app.bundleURL
    }
}

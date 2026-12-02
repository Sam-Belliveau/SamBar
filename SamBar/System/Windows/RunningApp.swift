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

    /// Apps that can own windows people use: Dock apps, and menu bar apps,
    /// whose settings windows have no Dock icon but are real windows. Parts of
    /// macOS that are menu bar apps too (Stage Manager draws its strip with
    /// normal-level windows) and background daemons are left out.
    init?(_ app: NSRunningApplication) {
        guard !app.isTerminated else { return nil }
        switch app.activationPolicy {
        case .regular:
            break
        case .accessory:
            guard Self.isUserApp(app) else { return nil }
        case .prohibited:
            return nil
        @unknown default:
            return nil
        }
        pid = app.processIdentifier
        bundleID = app.bundleIdentifier ?? ""
        name = app.localizedName ?? app.bundleURL?.deletingPathExtension().lastPathComponent ?? "App"
        bundleURL = app.bundleURL
    }

    /// Not SamBar itself, and not part of macOS.
    private static func isUserApp(_ app: NSRunningApplication) -> Bool {
        guard app.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return false }
        guard let path = app.bundleURL?.standardizedFileURL.path else { return false }
        return !path.hasPrefix("/System/")
    }
}

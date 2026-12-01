import AppKit
import OSLog

/// Keeps Rectangle and Rectangle Pro from placing windows underneath the bar.
///
/// The bar is a plain overlay window, so macOS reserves no space for it. Instead
/// Rectangle's gaps mirror the bar's own spacing: windows sit as far from the
/// screen edges, from each other, and from the top of the bar as pills are apart.
///
/// Rectangle applies its window gap at screen edges as well as between windows,
/// and adds the screen-edge gaps on top. So the window gap carries the spacing,
/// the side and top edge gaps are zero, and the bottom edge gap is just the bar.
enum RectangleGaps {
    struct Gaps: Equatable, Sendable {
        /// Between neighbouring windows.
        let window: Int
        /// Extra gap at the top, left and right screen edges.
        let edge: Int
        /// Extra gap at the bottom screen edge: the bar's height.
        let bottom: Int
    }

    private struct Variant {
        let bundleID: String
        let appName: String
    }

    private static let variants = [
        Variant(bundleID: "com.knollsoft.Hookshot", appName: "Rectangle Pro"),
        Variant(bundleID: "com.knollsoft.Rectangle", appName: "Rectangle"),
    ]

    static func gaps(barHeight: Double, spacing: Double) -> Gaps {
        Gaps(window: Int(spacing.rounded()), edge: 0, bottom: Int(barHeight.rounded(.up)))
    }

    /// Writes `gaps` to every installed variant whose values differ, then relaunches it.
    @MainActor
    static func apply(_ gaps: Gaps) {
        for variant in variants where isInstalled(variant) && current(variant) != gaps {
            write(gaps, to: variant)
            relaunch(variant)
            Logger.system.info("Set \(variant.appName) gaps: \(gaps.window)/\(gaps.edge)/\(gaps.bottom)")
        }
    }

    private static func isInstalled(_ variant: Variant) -> Bool {
        NSWorkspace.shared.urlForApplication(withBundleIdentifier: variant.bundleID) != nil
    }

    private static func current(_ variant: Variant) -> Gaps? {
        let domain = variant.bundleID as CFString
        CFPreferencesAppSynchronize(domain)
        func value(_ key: String) -> Int? {
            CFPreferencesCopyAppValue(key as CFString, domain) as? Int
        }
        guard let window = value("gapSize"), let edge = value("screenEdgeGapLeft"),
              let bottom = value("screenEdgeGapBottom"),
              value("screenEdgeGapTop") == edge, value("screenEdgeGapRight") == edge
        else { return nil }
        return Gaps(window: window, edge: edge, bottom: bottom)
    }

    private static func write(_ gaps: Gaps, to variant: Variant) {
        let domain = variant.bundleID as CFString
        let values: [String: Int] = [
            "gapSize": gaps.window,
            "screenEdgeGapTop": gaps.edge,
            "screenEdgeGapLeft": gaps.edge,
            "screenEdgeGapRight": gaps.edge,
            "screenEdgeGapBottom": gaps.bottom,
        ]
        for (key, value) in values {
            CFPreferencesSetAppValue(key as CFString, value as CFNumber, domain)
        }
        CFPreferencesAppSynchronize(domain)
    }

    /// Rectangle reads its gaps at launch, so a running copy is restarted.
    @MainActor
    private static func relaunch(_ variant: Variant) {
        let running = NSRunningApplication.runningApplications(withBundleIdentifier: variant.bundleID)
        guard !running.isEmpty, let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: variant.bundleID)
        else { return }
        running.forEach { $0.terminate() }
        Task {
            try? await Task.sleep(for: .seconds(1))
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.activates = false
            _ = try? await NSWorkspace.shared.openApplication(at: url, configuration: configuration)
        }
    }
}

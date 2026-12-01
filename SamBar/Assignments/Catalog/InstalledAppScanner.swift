import Foundation

/// Lists installed apps by walking the standard Applications folders, without
/// descending into app bundles (so helper apps inside other apps are skipped).
actor InstalledAppScanner {
    static let shared = InstalledAppScanner()

    private var cached: [InstalledApp]?

    func apps(rescan: Bool = false) -> [InstalledApp] {
        if let cached, !rescan { return cached }
        let found = Self.scan()
        cached = found
        return found
    }

    private static var searchRoots: [URL] {
        [
            URL(filePath: "/Applications"),
            URL(filePath: "/System/Applications"),
            // Safari ships in the System cryptex rather than /Applications.
            URL(filePath: "/System/Cryptexes/App/System/Applications"),
            FileManager.default.homeDirectoryForCurrentUser.appending(path: "Applications"),
        ]
    }

    private static func scan() -> [InstalledApp] {
        var byBundleID: [String: InstalledApp] = [:]
        for root in searchRoots {
            for app in appBundles(under: root) where byBundleID[app.bundleID] == nil {
                byBundleID[app.bundleID] = app
            }
        }
        return byBundleID.values.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private static func appBundles(under root: URL) -> [InstalledApp] {
        let options: FileManager.DirectoryEnumerationOptions = [.skipsPackageDescendants, .skipsHiddenFiles]
        let enumerator = FileManager.default.enumerator(at: root, includingPropertiesForKeys: nil, options: options)
        guard let enumerator else { return [] }
        return enumerator.compactMap { item in
            guard let url = item as? URL, url.pathExtension == "app" else { return nil }
            return installedApp(at: url)
        }
    }

    private static func installedApp(at url: URL) -> InstalledApp? {
        guard let bundle = Bundle(url: url), let bundleID = bundle.bundleIdentifier else { return nil }
        let name = FileManager.default.displayName(atPath: url.path).replacing(/\.app$/, with: "")
        return InstalledApp(bundleID: bundleID, name: name, url: url)
    }
}

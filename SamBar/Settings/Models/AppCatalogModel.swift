import Observation

/// Installed apps for the settings pickers, loaded in the background on demand.
@MainActor
@Observable
final class AppCatalogModel {
    private(set) var apps: [InstalledApp] = []
    private(set) var byBundleID: [String: InstalledApp] = [:]

    func load(rescan: Bool = false) async {
        let found = await InstalledAppScanner.shared.apps(rescan: rescan)
        apps = found
        byBundleID = Dictionary(found.map { ($0.bundleID.lowercased(), $0) }) { first, _ in first }
    }

    func app(bundleID: String) -> InstalledApp? {
        byBundleID[bundleID.lowercased()]
    }
}

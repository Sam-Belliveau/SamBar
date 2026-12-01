import Foundation

/// An app found on disk, for pickers and for expanding pattern rules.
struct InstalledApp: Sendable, Hashable, Identifiable {
    let bundleID: String
    let name: String
    let url: URL

    var id: String { bundleID }
}

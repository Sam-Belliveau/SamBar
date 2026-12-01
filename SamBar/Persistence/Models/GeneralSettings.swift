import Foundation
import SwiftData

/// App-wide behaviour that is not about how anything looks.
@Model
final class GeneralSettings: SingletonModel {
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    // MARK: Desktop assignments

    var assignmentSyncMode = AssignmentSyncMode.automatic
    /// Set once the existing macOS assignments have been imported, so an empty
    /// SamBar table never overwrites them.
    var hasImportedSystemAssignments = false

    // MARK: Window manager integration

    /// Keep Rectangle / Rectangle Pro's gaps matched to the bar (see `RectangleGaps`).
    var managesRectangleGaps = true

    // MARK: Monitoring

    /// Seconds between window scans. Workspace events trigger scans immediately;
    /// polling only catches window moves macOS doesn't announce.
    var windowScanInterval = 1.0

    init() {}
}

import Foundation
import SwiftData

/// App-wide behaviour that is not about how anything looks.
@Model
final class GeneralSettings: SingletonModel {
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    // MARK: Desktop assignments

    var assignmentSyncModeRaw = AssignmentSyncMode.automatic.rawValue
    /// Set once the existing macOS assignments have been imported, so an empty
    /// SamBar table never overwrites them.
    var hasImportedSystemAssignments = false

    // MARK: Bar

    /// Hide the bar on a display while it shows a full-screen app.
    var hidesInFullScreen = true

    // MARK: Window manager integration

    /// Keep Rectangle / Rectangle Pro's gaps matched to the bar (see `RectangleGaps`).
    var managesRectangleGaps = true

    // MARK: Monitoring

    /// Seconds between window scans. Workspace events trigger scans immediately;
    /// polling only catches window moves macOS doesn't announce.
    var windowScanInterval = 1.0

    init() {}
}

/// Typed access to options stored as raw strings. Persisting the raw value
/// (instead of the enum) lets schema migrations add options safely: a missing
/// or unrecognised value reads as the default rather than failing to decode.
extension GeneralSettings {
    var assignmentSyncMode: AssignmentSyncMode {
        get { AssignmentSyncMode(rawValue: assignmentSyncModeRaw) ?? .automatic }
        set { assignmentSyncModeRaw = newValue.rawValue }
    }
}

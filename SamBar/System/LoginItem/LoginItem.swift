import Observation
import OSLog
import ServiceManagement

/// "Open at Login", backed directly by ServiceManagement so the checkbox can
/// never disagree with System Settings → General → Login Items.
@MainActor
@Observable
final class LoginItem {
    private(set) var isEnabled = false

    init() {
        refresh()
    }

    func refresh() {
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            Logger.app.error("Updating login item failed: \(error)")
        }
        refresh()
    }
}

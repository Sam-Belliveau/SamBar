import AppKit
import OSLog

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var services: AppServices?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // As a unit-test host the app must stay inert: no bars, no Dock restarts.
        guard ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] == nil else { return }
        let services = AppServices()
        services.start()
        NSApp.mainMenu = MainMenu.make(settingsTarget: self, settingsAction: #selector(openSettings))
        #if DEBUG
        NSApp.mainMenu?.items.last?.submenu?.addItem(
            withTitle: "Material Lab",
            action: #selector(openMaterialLab),
            keyEquivalent: ""
        ).target = self
        #endif
        self.services = services
        Logger.app.info("SamBar started")
    }

    @objc
    private func openSettings() {
        services?.openSettings(nil)
    }

    #if DEBUG
    @objc
    private func openMaterialLab() {
        services?.showMaterialLab()
    }
    #endif

    /// Launching SamBar again (from Finder or Spotlight) opens its settings.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        services?.openSettings(nil)
        return false
    }
}

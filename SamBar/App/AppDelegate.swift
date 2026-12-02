import AppKit
import OSLog

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var services: AppServices?
    private var terminationSignal: (any DispatchSourceSignal)?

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
        quitCleanlyOnTerminationSignal()
        Logger.app.info("SamBar started")
    }

    func applicationWillTerminate(_ notification: Notification) {
        services?.tearDown()
    }

    /// `kill`/`pkill` send SIGTERM, which would skip `applicationWillTerminate`.
    private func quitCleanlyOnTerminationSignal() {
        signal(SIGTERM, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
        source.setEventHandler { MainActor.assumeIsolated { NSApp.terminate(nil) } }
        source.resume()
        terminationSignal = source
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

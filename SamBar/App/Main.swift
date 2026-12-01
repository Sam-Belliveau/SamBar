import AppKit

/// Entry point. SamBar is an agent app (no Dock icon) driven by AppKit, with
/// SwiftUI hosted inside its windows.
@main
enum Main {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
        withExtendedLifetime(delegate) {}
    }
}

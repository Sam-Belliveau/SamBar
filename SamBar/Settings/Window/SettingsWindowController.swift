import AppKit
import SwiftUI

/// Owns the settings window. While it is open SamBar shows in the Dock and
/// ⌘-Tab like a normal app; when it closes SamBar goes back to being an agent.
@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private let makeContent: @MainActor () -> AnyView
    private let navigation = SettingsNavigation()
    private var window: NSWindow?

    init(makeContent: @escaping @MainActor () -> AnyView) {
        self.makeContent = makeContent
    }

    func show(_ section: SettingsSection?) {
        if let section { navigation.selection = section }
        let window = window ?? makeWindow()
        self.window = window
        NSApp.setActivationPolicy(.regular)
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }

    private func makeWindow() -> NSWindow {
        let content = makeContent().environment(navigation)
        let window = NSWindow(contentViewController: NSHostingController(rootView: content))
        window.title = "SamBar Settings"
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.toolbarStyle = .unified
        window.setContentSize(NSSize(width: 820, height: 600))
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        window.setFrameAutosaveName("SamBarSettings")
        return window
    }
}

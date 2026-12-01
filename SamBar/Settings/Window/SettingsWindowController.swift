import AppKit
import SwiftUI

/// Owns the settings window. While it is open SamBar shows in the Dock and
/// ⌘-Tab like a normal app; when it closes SamBar goes back to being an agent.
@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private let makeContent: @MainActor () -> AnyView
    private let navigation = SettingsNavigation()
    private var window: NSWindow?
    private var titleTracking: Task<Void, Never>?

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
        // Settings windows can be closed and resized, but not minimized, zoomed
        // or made full screen.
        window.styleMask = [.titled, .closable, .resizable, .fullSizeContentView]
        window.collectionBehavior.insert(.fullScreenNone)
        window.standardWindowButton(.zoomButton)?.isEnabled = false
        window.toolbarStyle = .unified
        window.setContentSize(NSSize(width: 820, height: 600))
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        window.setFrameAutosaveName("SamBarSettings")
        // The window's title names the visible pane, as in System Settings.
        titleTracking = ObservationTracking.track { [navigation] in
            (navigation.selection ?? .application).title
        } onChange: { [weak window] title in
            window?.title = title
        }
        return window
    }
}

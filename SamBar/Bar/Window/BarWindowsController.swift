import AppKit
import SwiftUI

/// Keeps exactly one `BarPanel` on each connected screen, sized from `BarMetrics`,
/// and takes it off screens that are showing a full-screen app.
@MainActor
final class BarWindowsController {
    typealias ContentFactory = @MainActor (ScreenDescriptor) -> NSView
    typealias HiddenDisplays = @MainActor ([ScreenDescriptor]) -> Set<CGDirectDisplayID>

    private let metrics: @MainActor () -> BarMetrics
    private let hiddenDisplays: HiddenDisplays
    private let makeContent: ContentFactory
    private var panels: [CGDirectDisplayID: BarPanel] = [:]
    private var hidden: Set<CGDirectDisplayID> = []
    /// Holds the bar windows still during desktop swipes; nil if unavailable.
    private lazy var stickySpace = StickySpace()
    private var tasks: [Task<Void, Never>] = []

    init(
        metrics: @escaping @MainActor () -> BarMetrics,
        hiddenDisplays: @escaping HiddenDisplays,
        makeContent: @escaping ContentFactory
    ) {
        self.metrics = metrics
        self.hiddenDisplays = hiddenDisplays
        self.makeContent = makeContent
    }

    func start() {
        let screenChanges = NotificationCenter.default
            .notifications(named: NSApplication.didChangeScreenParametersNotification)
        tasks.append(Task { [weak self] in
            for await _ in screenChanges.map({ _ in () }) {
                self?.syncPanels()
            }
        })
        tasks.append(ObservationTracking.track { [metrics] in
            metrics().windowHeight
        } onChange: { [weak self] _ in
            self?.layoutPanels()
        })
        tasks.append(ObservationTracking.track { [hiddenDisplays] in
            hiddenDisplays(NSScreen.screens.compactMap(ScreenDescriptor.init))
        } onChange: { [weak self] hidden in
            self?.hidden = hidden
            self?.layoutPanels()
        })
        syncPanels()
    }

    /// Creates panels for new screens and closes panels of removed ones.
    private func syncPanels() {
        let screens = NSScreen.screens.compactMap(ScreenDescriptor.init)
        let current = Set(screens.map(\.displayID))
        for (id, panel) in panels where !current.contains(id) {
            panel.close()
            panels[id] = nil
        }
        for screen in screens where panels[screen.displayID] == nil {
            let panel = BarPanel()
            panel.contentView = makeContent(screen)
            panels[screen.displayID] = panel
        }
        layoutPanels()
    }

    private func layoutPanels() {
        let height = metrics().windowHeight
        for screen in NSScreen.screens {
            guard let id = screen.displayID, let panel = panels[id] else { continue }
            let frame = CGRect(x: screen.frame.minX, y: screen.frame.minY, width: screen.frame.width, height: height)
            panel.setFrame(frame, display: true)
            guard !hidden.contains(id) else {
                panel.orderOut(nil)
                continue
            }
            let wasOffScreen = !panel.isVisible
            panel.orderFrontRegardless()
            // A window has a WindowServer ID only once it is on screen, and
            // ordering it out takes it out of the sticky space.
            if wasOffScreen { stickySpace?.adopt(CGWindowID(panel.windowNumber)) }
        }
    }
}

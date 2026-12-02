import AppKit
import SwiftUI

/// Keeps exactly one `BarPanel` on each connected screen, sized from `BarMetrics`.
@MainActor
final class BarWindowsController {
    typealias ContentFactory = @MainActor (ScreenDescriptor) -> NSView

    private let metrics: @MainActor () -> BarMetrics
    private let makeContent: ContentFactory
    private var panels: [CGDirectDisplayID: BarPanel] = [:]
    /// Holds the bar windows still during desktop swipes; nil if unavailable.
    private lazy var stickySpace = StickySpace()
    private var tasks: [Task<Void, Never>] = []

    init(
        metrics: @escaping @MainActor () -> BarMetrics,
        makeContent: @escaping ContentFactory
    ) {
        self.metrics = metrics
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
            metrics().panelHeight
        } onChange: { [weak self] _ in
            self?.layoutPanels()
        })
        syncPanels()
    }

    /// The display and frame of the bar window under a screen point.
    func panel(at point: CGPoint) -> (CGDirectDisplayID, CGRect)? {
        panels.first { $0.value.isVisible && $0.value.frame.contains(point) }.map { ($0.key, $0.value.frame) }
    }

    /// Called when SamBar quits.
    func tearDown() {
        stickySpace?.destroy()
    }

    /// Creates panels for new screens and closes panels of removed ones.
    private func syncPanels() {
        let screens = NSScreen.screens.compactMap(ScreenDescriptor.init)
        let current = Set(screens.map(\.displayID))
        for (id, panel) in panels where !current.contains(id) {
            panel.close()
            panels[id] = nil
        }
        var created: [BarPanel] = []
        for screen in screens where panels[screen.displayID] == nil {
            let panel = BarPanel()
            panel.contentView = makeContent(screen)
            panels[screen.displayID] = panel
            created.append(panel)
        }
        layoutPanels()
        // A window has a WindowServer ID only once it is on screen.
        for panel in created {
            stickySpace?.adopt(CGWindowID(panel.windowNumber))
        }
    }

    private func layoutPanels() {
        let height = metrics().panelHeight
        for screen in NSScreen.screens {
            guard let id = screen.displayID, let panel = panels[id] else { continue }
            let frame = CGRect(x: screen.frame.minX, y: screen.frame.minY, width: screen.frame.width, height: height)
            panel.setFrame(frame, display: true)
            panel.orderFrontRegardless()
        }
    }
}

import AppKit
import SwiftUI

/// Keeps exactly one `BarPanel` on each connected screen, sized from `BarMetrics`.
@MainActor
final class BarWindowsController {
    typealias ContentFactory = @MainActor (ScreenDescriptor) -> NSView

    private let metrics: @MainActor () -> BarMetrics
    private let appearance: @MainActor () -> BarAppearance
    private let makeContent: ContentFactory
    private var panels: [CGDirectDisplayID: BarPanel] = [:]
    private var tasks: [Task<Void, Never>] = []

    init(
        metrics: @escaping @MainActor () -> BarMetrics,
        appearance: @escaping @MainActor () -> BarAppearance,
        makeContent: @escaping ContentFactory
    ) {
        self.metrics = metrics
        self.appearance = appearance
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
        // Glass renders light or dark from the window's appearance, so set it there.
        tasks.append(ObservationTracking.track { [appearance] in
            appearance()
        } onChange: { [weak self] _ in
            self?.applyAppearance()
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
        applyAppearance()
        layoutPanels()
    }

    private func applyAppearance() {
        let nsAppearance = appearance().nsAppearance
        for panel in panels.values {
            panel.appearance = nsAppearance
        }
    }

    private func layoutPanels() {
        let height = metrics().windowHeight
        for screen in NSScreen.screens {
            guard let id = screen.displayID, let panel = panels[id] else { continue }
            let frame = CGRect(x: screen.frame.minX, y: screen.frame.minY, width: screen.frame.width, height: height)
            panel.setFrame(frame, display: true)
            panel.orderFrontRegardless()
        }
    }
}

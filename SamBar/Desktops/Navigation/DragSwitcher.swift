import AppKit
import Observation
import OSLog
import SwiftUI

/// Switches desktops while the user drags something (usually a window by its
/// title bar) and rests the pointer on a desktop pill.
///
/// macOS carries a window being dragged along when the desktop changes, so this
/// moves windows between desktops without SamBar touching them or the pointer.
/// The bar receives no pointer events while another app owns the drag, so this
/// notices a mouse-down anywhere (a global monitor, which needs no extra
/// permission for mouse events) and then follows the pointer until release.
@MainActor
@Observable
final class DragSwitcher {
    /// The desktop pill under a dragged pointer, drawn as hovered.
    private(set) var target: Desktop.ID?

    @ObservationIgnored private let isEnabled: @MainActor () -> Bool
    @ObservationIgnored private let delay: @MainActor () -> Double
    @ObservationIgnored private let panelAt: @MainActor (CGPoint) -> (CGDirectDisplayID, CGRect)?
    @ObservationIgnored private let switchTo: @MainActor (Desktop.ID) -> Void
    @ObservationIgnored private var frames: [CGDirectDisplayID: [Desktop.ID: CGRect]] = [:]
    @ObservationIgnored private var monitor: Any?
    @ObservationIgnored private var tracking: Task<Void, Never>?
    @ObservationIgnored private var dwell: Dwell?

    private struct Dwell {
        let desktop: Desktop.ID
        let since: ContinuousClock.Instant
        var hasSwitched = false
    }

    init(
        isEnabled: @escaping @MainActor () -> Bool,
        delay: @escaping @MainActor () -> Double,
        panelAt: @escaping @MainActor (CGPoint) -> (CGDirectDisplayID, CGRect)?,
        switchTo: @escaping @MainActor (Desktop.ID) -> Void
    ) {
        self.isEnabled = isEnabled
        self.delay = delay
        self.panelAt = panelAt
        self.switchTo = switchTo
    }

    func start() {
        guard monitor == nil else { return }
        monitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .leftMouseDragged]) { [weak self] _ in
            MainActor.assumeIsolated { self?.beginTracking() }
        }
    }

    /// Records where a desktop pill is, in its bar window's top-left coordinates.
    func setFrame(_ frame: CGRect?, for desktop: Desktop.ID, on display: CGDirectDisplayID) {
        frames[display, default: [:]][desktop] = frame
    }

    // MARK: Tracking

    private func beginTracking() {
        guard tracking == nil, isEnabled() else { return }
        tracking = Task { [weak self] in
            while NSEvent.pressedMouseButtons & 1 != 0, !Task.isCancelled {
                self?.follow(NSEvent.mouseLocation)
                try? await Task.sleep(for: .milliseconds(30))
            }
            self?.endTracking()
        }
    }

    private func endTracking() {
        tracking = nil
        dwell = nil
        if target != nil { target = nil }
    }

    private func follow(_ point: CGPoint) {
        let hit = desktop(at: point)
        if target != hit { target = hit }
        guard let hit else {
            dwell = nil
            return
        }
        if dwell?.desktop != hit { dwell = Dwell(desktop: hit, since: .now) }
        guard let current = dwell, !current.hasSwitched,
              ContinuousClock.now - current.since >= .milliseconds(Int(delay() * 1000))
        else { return }
        dwell?.hasSwitched = true
        Logger.desktops.notice("Dragged pointer rested on a desktop pill; switching")
        switchTo(hit)
    }

    private func desktop(at point: CGPoint) -> Desktop.ID? {
        guard let (display, panel) = panelAt(point) else { return nil }
        let local = CGPoint(x: point.x - panel.minX, y: panel.maxY - point.y)
        return frames[display]?.first { $0.value.contains(local) }?.key
    }
}

extension EnvironmentValues {
    /// The display whose bar a view is in.
    @Entry var barDisplayID: CGDirectDisplayID = 0
}

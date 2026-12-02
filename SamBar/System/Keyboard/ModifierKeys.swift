import AppKit
import Observation

/// Whether Shift alone is held, wherever focus is, so the bar can show which
/// window a Shift-click would close.
@MainActor
@Observable
final class ModifierKeys {
    private(set) var isShiftOnly = false

    @ObservationIgnored private var monitors: [Any] = []

    func start() {
        guard monitors.isEmpty else { return }
        update(NSEvent.modifierFlags)
        // Watching other apps' modifier keys needs Accessibility, which SamBar has.
        if let global = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged, handler: { [weak self] event in
            MainActor.assumeIsolated { self?.update(event.modifierFlags) }
        }) {
            monitors.append(global)
        }
        if let local = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged, handler: { [weak self] event in
            MainActor.assumeIsolated { self?.update(event.modifierFlags) }
            return event
        }) {
            monitors.append(local)
        }
    }

    /// Picks up a change a monitor missed, such as one made before Accessibility access.
    func refresh() {
        update(NSEvent.modifierFlags)
    }

    nonisolated static func isShiftOnly(_ flags: NSEvent.ModifierFlags) -> Bool {
        flags.intersection([.shift, .command, .option, .control]) == .shift
    }

    private func update(_ flags: NSEvent.ModifierFlags) {
        let isShiftOnly = Self.isShiftOnly(flags)
        if self.isShiftOnly != isShiftOnly { self.isShiftOnly = isShiftOnly }
    }
}

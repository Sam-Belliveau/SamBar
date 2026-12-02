import AppKit

/// Forwards the workspace events macOS *does* announce to the monitor, so the
/// bar reacts instantly instead of waiting for the next poll.
@MainActor
final class WorkspaceEventRelay {
    private let monitor: DesktopMonitor
    private var tasks: [Task<Void, Never>] = []
    private var runningAppsObservation: NSKeyValueObservation?

    init(monitor: DesktopMonitor) {
        self.monitor = monitor
    }

    func start() {
        let workspace = NSWorkspace.shared.notificationCenter
        let appListChanges: [Notification.Name] = [
            NSWorkspace.didLaunchApplicationNotification,
            NSWorkspace.didTerminateApplicationNotification,
            NSWorkspace.didHideApplicationNotification,
            NSWorkspace.didUnhideApplicationNotification,
        ]
        for name in appListChanges {
            observe(name, on: workspace) { [weak self] _ in self?.publishRunningApps() }
        }
        observe(NSWorkspace.didActivateApplicationNotification, on: workspace) { [weak self] note in
            self?.publishActivation(note)
        }
        for name in [NSWorkspace.activeSpaceDidChangeNotification, NSWorkspace.didWakeNotification] {
            observe(name, on: workspace) { [weak self] _ in self?.requestScan() }
        }
        observe(NSApplication.didChangeScreenParametersNotification, on: .default) { [weak self] _ in
            self?.requestScan()
        }
        // Menu bar apps launch and quit without the notifications above.
        runningAppsObservation = NSWorkspace.shared.observe(\.runningApplications) { [weak self] _, _ in
            Task { @MainActor in self?.publishRunningApps() }
        }
        publishRunningApps()
        if let frontmost = NSWorkspace.shared.frontmostApplication?.processIdentifier {
            Task { await monitor.noteActivated(frontmost) }
        }
    }

    func stop() {
        tasks.forEach { $0.cancel() }
        tasks.removeAll()
        runningAppsObservation = nil
    }

    private func observe(
        _ name: Notification.Name,
        on center: NotificationCenter,
        handler: @escaping @MainActor (Notification) -> Void
    ) {
        tasks.append(Task {
            for await note in center.notifications(named: name) {
                handler(note)
            }
        })
    }

    private func publishRunningApps() {
        let running = NSWorkspace.shared.runningApplications.compactMap(RunningApp.init)
        Task { await monitor.setRunningApps(running) }
    }

    private func publishActivation(_ note: Notification) {
        let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
        guard let pid = app?.processIdentifier else { return }
        Task { await monitor.noteActivated(pid) }
    }

    private func requestScan() {
        Task { await monitor.scan() }
    }
}

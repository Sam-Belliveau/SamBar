import AppKit
import SwiftUI

/// The composition root: creates every long-lived object once, connects them,
/// and hands views what they need through the environment.
@MainActor
final class AppServices {
    let store: SettingsStore
    let loginItem = LoginItem()
    let permissions = PermissionsModel()
    let appCatalog = AppCatalogModel()
    let desktops: DesktopsModel
    let calendar = CalendarModel()
    let google = GoogleAccount()
    let assignments: AssignmentCoordinator

    private let relay: WorkspaceEventRelay
    private let navigator: DesktopNavigator
    private let rectangle: RectangleGapsSync
    private let backdrop = BackdropCapture()
    private var backdropTracking: Task<Void, Never>?
    private var screenTracking: Task<Void, Never>?
    private lazy var bars = BarWindowsController(
        metrics: { [store] in BarMetrics(style: store.style) },
        appearance: { [store] in store.style.appearance },
        makeContent: makeBarView
    )
    private lazy var settingsWindow = SettingsWindowController(makeContent: { [weak self] in
        guard let self else { return AnyView(EmptyView()) }
        return AnyView(SettingsRootView().modifier(SamBarEnvironment(services: self)))
    })
    private var scanIntervalTracking: Task<Void, Never>?

    init() {
        store = SettingsStore(container: ModelContainerFactory.make(syncWithICloud: ICloudPreference.isEnabled))
        let monitor = DesktopMonitor()
        desktops = DesktopsModel(monitor: monitor)
        relay = WorkspaceEventRelay(monitor: monitor)
        navigator = DesktopNavigator(model: desktops)
        assignments = AssignmentCoordinator(store: store, desktops: desktops)
        rectangle = RectangleGapsSync(store: store)
        google.onChange = { [calendar] in calendar.refresh() }
    }

    func start() {
        desktops.start()
        relay.start()
        let monitor = desktops.monitor
        scanIntervalTracking = ObservationTracking.track { [store] in
            store.general.windowScanInterval
        } onChange: { seconds in
            Task { await monitor.setScanInterval(seconds) }
        }
        Task { await desktops.monitor.start() }
        calendar.start { [store] in store.calendar }
        assignments.start()
        rectangle.start()
        bars.start()
        startBackdropCapture()
        // Generate the glass's blue-noise texture off the main thread before it is needed.
        Task.detached(priority: .utility) { _ = BlueNoise.texture }
    }

    /// Keeps the backdrop streams in step with the material, bar height and
    /// permission, and restarts them when displays are added or rearranged.
    private func startBackdropCapture() {
        let screenChanges = NotificationCenter.default
            .notifications(named: NSApplication.didChangeScreenParametersNotification)
        screenTracking = Task { [backdrop] in
            for await _ in screenChanges.map({ _ in () }) {
                await backdrop.restart()
            }
        }
        backdropTracking = ObservationTracking.track { [store, permissions] in
            BackdropCapture.Request(
                isEnabled: store.style.material == .samBarGlass,
                barHeight: BarMetrics(style: store.style).windowHeight,
                hasPermission: permissions.hasScreenCapture
            )
        } onChange: { [backdrop] request in
            Task { await backdrop.apply(request) }
        }
    }

    func openSettings(_ section: SettingsSection?) {
        settingsWindow.show(section)
    }

    var barActions: BarActions {
        BarActions(
            showDesktop: { [navigator] desktop in Task { await navigator.show(desktop) } },
            focusApp: { [navigator] app, desktop in Task { await navigator.focus(app, on: desktop) } },
            openEvent: { [store] event in CalendarOpener.open(event, action: store.calendar.clickAction) },
            openCalendar: { [store] in CalendarOpener.openCalendar(action: store.calendar.clickAction) },
            openSettings: { [weak self] section in self?.openSettings(section) }
        )
    }

    private func makeBarView(for screen: ScreenDescriptor) -> NSView {
        let root = BarRootView(screen: screen)
            .environment(\.backdropFeed, backdrop.feed(for: screen.displayID))
            .modifier(SamBarEnvironment(services: self))
        let view = NSHostingView(rootView: root)
        view.sizingOptions = []
        return view
    }
}

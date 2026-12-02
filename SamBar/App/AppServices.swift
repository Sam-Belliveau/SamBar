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
    private lazy var bars = BarWindowsController(
        metrics: { [store] in BarMetrics(style: store.style) },
        makeContent: makeBarView
    )
    private lazy var settingsWindow = SettingsWindowController(makeContent: { [weak self] in
        guard let self else { return AnyView(EmptyView()) }
        return AnyView(SettingsRootView().modifier(SamBarEnvironment(services: self)))
    })
    private(set) lazy var dragSwitcher = DragSwitcher(
        isEnabled: { [store] in store.desktops.switchesWhileDragging },
        delay: { [store] in store.desktops.dragSwitchDelay },
        panelAt: { [weak self] point in self?.bars.panel(at: point) },
        switchTo: { [weak self] id in self?.showDesktop(id) }
    )
    private var scanIntervalTracking: Task<Void, Never>?
    private var hotKeyTracking: Task<Void, Never>?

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
        startRestartDockShortcut()
        rectangle.start()
        bars.start()
        dragSwitcher.start()
    }

    func tearDown() {
        bars.tearDown()
    }

    private func showDesktop(_ id: Desktop.ID) {
        guard let desktop = desktops.snapshot.allDesktops.first(where: { $0.id == id }) else { return }
        Task { [navigator] in await navigator.show(desktop) }
    }

    private func startRestartDockShortcut() {
        let hotKey = GlobalHotKey { [assignments] in
            Task { await assignments.restartDock() }
        }
        hotKeyTracking = ObservationTracking.track { [store] in
            store.general.restartDockShortcut
        } onChange: { combo in
            hotKey.register(combo)
        }
    }

    #if DEBUG
    func showMaterialLab() {
        MaterialLab.show(content: MaterialLabView().modifier(SamBarEnvironment(services: self)))
    }
    #endif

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
            .modifier(SamBarEnvironment(services: self))
        let view = NSHostingView(rootView: root)
        view.sizingOptions = []
        return view
    }
}

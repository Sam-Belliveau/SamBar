import CoreGraphics
import Testing
@testable import SamBar

@Suite("Desktop snapshots")
struct SnapshotBuilderTests {
    private let display = ManagedDisplay(
        identifier: "Main",
        currentSpaceID: 20,
        spaces: [
            ManagedSpace(id: 10, uuid: "", kind: .desktop),
            ManagedSpace(id: 20, uuid: "B", kind: .desktop),
            ManagedSpace(id: 30, uuid: "F", kind: .fullscreen),
            ManagedSpace(id: 40, uuid: "C", kind: .desktop),
        ]
    )

    private func build(
        windows: [WindowRecord],
        spaces: [CGWindowID: [UInt64]],
        resolver: AssignmentResolver = .empty
    ) -> DesktopsSnapshot {
        SnapshotBuilder(
            displays: [display],
            windows: windows,
            windowSpaces: spaces,
            apps: [1: Fixtures.app(1, "com.example.Mail", "Mail"), 2: Fixtures.app(2, "com.example.Chat", "Chat")],
            recency: [2: 5],
            resolver: resolver
        ).build()
    }

    @Test("Numbers desktops in order, skipping fullscreen spaces")
    func numbering() {
        let desktops = build(windows: [], spaces: [:]).allDesktops
        #expect(desktops.map(\.number) == [1, 2, 3])
        #expect(desktops.map(\.id) == [10, 20, 40])
        #expect(desktops.map(\.isActive) == [false, true, false])
    }

    @Test("Knows when a display is showing a full-screen app")
    func fullScreen() {
        #expect(!build(windows: [], spaces: [:]).showsFullScreenApp(forDisplayUUID: "X", isMainScreen: true))
        let onFullScreen = ManagedDisplay(identifier: "Main", currentSpaceID: 30, spaces: display.spaces)
        let snapshot = SnapshotBuilder(
            displays: [onFullScreen], windows: [], windowSpaces: [:], apps: [:], recency: [:], resolver: .empty
        ).build()
        #expect(snapshot.showsFullScreenApp(forDisplayUUID: "X", isMainScreen: false))
        #expect(snapshot.allDesktops.map(\.isActive) == [false, false, false])
    }

    @Test("Groups an app's windows on each desktop, frontmost first")
    func grouping() {
        let snapshot = build(
            windows: [Fixtures.window(7, pid: 1), Fixtures.window(8, pid: 2), Fixtures.window(9, pid: 1)],
            spaces: [7: [10], 8: [10], 9: [10]]
        )
        let first = snapshot.allDesktops[0]
        #expect(first.apps.map(\.name) == ["Mail", "Chat"])
        #expect(first.apps[0].windowIDs == [7, 9])
        #expect(first.apps[1].recency == 5)
    }

    @Test("Ignores windows on every desktop or on none")
    func stickyAndHiddenWindows() {
        let snapshot = build(
            windows: [Fixtures.window(7, pid: 1), Fixtures.window(8, pid: 2)],
            spaces: [7: [10, 20], 8: []]
        )
        let appCounts = snapshot.allDesktops.map(\.apps.count)
        #expect(appCounts == [0, 0, 0])
    }

    @Test("Marks an app visiting when it sits on another desktop than its assignment")
    func visiting() {
        let resolver = AssignmentResolver(explicit: ["com.example.mail": 3], patterns: [])
        let snapshot = build(windows: [Fixtures.window(7, pid: 1)], spaces: [7: [10]], resolver: resolver)
        let app = snapshot.allDesktops[0].apps[0]
        #expect(app.isVisiting)
        #expect(app.assignedDesktop == 3)
    }

    @Test(
        "Visiting rule",
        arguments: [
            (assigned: nil as Int?, current: 1, expected: false),
            (assigned: 0, current: 1, expected: false),
            (assigned: 1, current: 1, expected: false),
            (assigned: 2, current: 1, expected: true),
            (assigned: 9, current: 1, expected: false),
        ]
    )
    func visitingRule(case: (assigned: Int?, current: Int, expected: Bool)) {
        let visiting = SnapshotBuilder.isVisiting(assigned: `case`.assigned, current: `case`.current, desktopCount: 3)
        #expect(visiting == `case`.expected)
    }
}

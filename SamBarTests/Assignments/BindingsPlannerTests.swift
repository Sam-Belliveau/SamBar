import Foundation
import Testing
@testable import SamBar

@Suite("macOS binding plans")
struct BindingsPlannerTests {
    private let uuids = [1: "", 2: "UUID-2", 7: "UUID-7"]
    private let installed = [
        InstalledApp(bundleID: "com.adobe.Illustrator", name: "Illustrator", url: URL(filePath: "/A.app")),
        InstalledApp(bundleID: "com.apple.Safari", name: "Safari", url: URL(filePath: "/S.app")),
    ]

    @Test("Explicit rules, expanded patterns and All Desktops")
    func plan() {
        let resolver = AssignmentResolver(
            explicit: ["com.apple.safari": 2, "com.example.everywhere": 0],
            patterns: [.init(desktop: 7, source: #"^com\.adobe\."#)]
        )
        let bindings = BindingsPlanner.bindings(resolver: resolver, installed: installed, desktopUUIDs: uuids)
        #expect(bindings == [
            "com.apple.safari": "UUID-2",
            "com.example.everywhere": "AllSpaces",
            "com.adobe.illustrator": "UUID-7",
        ])
    }

    @Test("Skips desktops that don't exist right now")
    func missingDesktop() {
        let resolver = AssignmentResolver(explicit: ["com.apple.safari": 12], patterns: [])
        #expect(BindingsPlanner.bindings(resolver: resolver, installed: installed, desktopUUIDs: uuids).isEmpty)
    }

    @Test("Keeps bindings to unknown desktops, drops ones SamBar no longer wants")
    func preservesUnknown() {
        let current = ["com.other.app": "OTHER-MONITOR", "com.removed.app": "UUID-2"]
        let bindings = BindingsPlanner.bindings(
            resolver: .empty,
            installed: [],
            desktopUUIDs: uuids,
            preservingUnknownFrom: current
        )
        #expect(bindings == ["com.other.app": "OTHER-MONITOR"])
    }

    @Test func changeCount() {
        let count = BindingsPlanner.changeCount(from: ["a": "1", "b": "2"], to: ["a": "1", "b": "3", "c": "4"])
        #expect(count == 2)
    }
}

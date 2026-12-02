import CoreGraphics
import Testing
@testable import SamBar

@Suite("Window catalog")
struct WindowCatalogTests {
    private static func window(pid: pid_t = 1, layer: Int = 0, size: CGFloat = 400) -> WindowList.Description {
        let bounds = CGRect(x: 0, y: 0, width: size, height: size)
        return WindowList.Description(ownerPID: pid, layer: layer, alpha: 1, bounds: bounds)
    }

    @Test("Describes only windows it hasn't seen")
    func describesNewWindowsOnly() {
        var catalog = WindowCatalog()
        var asked: [[CGWindowID]] = []
        let describe: ([CGWindowID]) -> [CGWindowID: WindowList.Description] = { ids in
            asked.append(ids)
            return Dictionary(uniqueKeysWithValues: ids.map { ($0, Self.window()) })
        }
        _ = catalog.records(for: [1, 2], describe: describe)
        let records = catalog.records(for: [2, 1, 3], describe: describe)
        #expect(asked == [[1, 2], [3]])
        #expect(records.map(\.id) == [2, 1, 3])
    }

    @Test("Keeps only normal, visible, real-sized windows")
    func filters() {
        var catalog = WindowCatalog()
        let records = catalog.records(for: [1, 2, 3]) { _ in
            [1: Self.window(), 2: Self.window(layer: 3), 3: Self.window(size: 20)]
        }
        #expect(records.map(\.id) == [1])
    }

    @Test("Describes everything again every refresh interval")
    func refreshes() {
        var catalog = WindowCatalog()
        var count = 0
        for _ in 0..<WindowCatalog.refreshInterval {
            _ = catalog.records(for: [1]) { ids in
                count += ids.count
                return [1: Self.window()]
            }
        }
        #expect(count == 2)
    }
}

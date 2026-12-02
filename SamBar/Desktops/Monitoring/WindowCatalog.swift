import CoreGraphics

/// Remembers what each window is, so a scan only asks the WindowServer to
/// describe windows it hasn't seen before.
///
/// Owner and level never change. Size can, so everything is described afresh
/// every `refreshInterval` scans, which also keeps the size filter honest.
struct WindowCatalog {
    static let refreshInterval = 30

    private var known: [CGWindowID: WindowList.Description] = [:]
    private var scansSinceRefresh = 0

    /// Normal windows among `ids`, in the order given.
    mutating func records(
        for ids: [CGWindowID],
        describe: ([CGWindowID]) -> [CGWindowID: WindowList.Description] = WindowList.describe
    ) -> [WindowRecord] {
        scansSinceRefresh += 1
        let refreshesAll = scansSinceRefresh >= Self.refreshInterval
        if refreshesAll { scansSinceRefresh = 0 }
        let live = Set(ids)
        known = known.filter { live.contains($0.key) }
        let unknown = refreshesAll ? ids : ids.filter { known[$0] == nil }
        if !unknown.isEmpty {
            known.merge(describe(unknown)) { _, fresh in fresh }
        }
        return ids.compactMap { id in known[id]?.record(id) }
    }
}

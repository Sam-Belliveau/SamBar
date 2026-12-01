import Observation

/// What AppKit's glass can be tuned with, read from the bar's own glass views.
///
/// The inputs are private and differ between macOS versions, so rather than
/// list them in code, each `GlassTuner` reports the numeric inputs it finds,
/// with AppKit's value for each, and the settings show exactly those.
@MainActor
@Observable
final class GlassCatalog {
    struct Input: Identifiable, Hashable, Sendable {
        let filter: String
        let input: String
        /// AppKit's own value.
        let defaultValue: Double

        var id: String { "\(filter).\(input)" }
    }

    static let shared = GlassCatalog()

    /// In the order AppKit's layers hold them.
    private(set) var inputs: [GlassLayerKind: [Input]] = [:]
    /// AppKit's own value for each `GlassViewProperty` the view has.
    private(set) var properties: [GlassLayerKind: [String: Double]] = [:]

    private init() {}

    /// Adds anything not seen before. Deferred, because tuners report while
    /// views update, when changing observed state isn't allowed.
    func record(_ found: [Input], properties foundProperties: [String: Double], for kind: GlassLayerKind) {
        guard hasNew(found, foundProperties, for: kind) else { return }
        Task { @MainActor in
            var known = Set((self.inputs[kind] ?? []).map(\.id))
            self.inputs[kind, default: []].append(contentsOf: found.filter { known.insert($0.id).inserted })
            self.properties[kind, default: [:]].merge(foundProperties) { old, _ in old }
        }
    }

    private func hasNew(_ found: [Input], _ foundProperties: [String: Double], for kind: GlassLayerKind) -> Bool {
        let known = Set((inputs[kind] ?? []).map(\.id))
        return found.contains { !known.contains($0.id) }
            || foundProperties.keys.contains { properties[kind]?[$0] == nil }
    }
}

/// Computes the exact `com.apple.spaces` app-bindings table SamBar's rules imply.
/// Pure, so the precedence rules are unit-testable.
enum BindingsPlanner {
    /// - Parameters:
    ///   - desktopUUIDs: Desktop number → Mission Control UUID, for desktops that exist.
    ///   - current: The live table. Entries pointing at desktops that don't exist right
    ///     now (another monitor's, say) are kept, since SamBar can't map them to a number.
    static func bindings(
        resolver: AssignmentResolver,
        installed: [InstalledApp],
        desktopUUIDs: [Int: String],
        preservingUnknownFrom current: [String: String] = [:]
    ) -> [String: String] {
        let known = Set(desktopUUIDs.values).union([SpacesAppBindings.allDesktops])
        var bindings = current.filter { !known.contains($0.value) }
        for (bundleID, desktop) in resolver.explicit {
            bindings[bundleID] = nil
            if let value = bindingValue(desktop, desktopUUIDs) { bindings[bundleID] = value }
        }
        for app in installed where bindings[app.bundleID.lowercased()] == nil {
            guard
                resolver.explicit[app.bundleID.lowercased()] == nil,
                let desktop = resolver.desktop(forBundleID: app.bundleID, name: app.name),
                let value = bindingValue(desktop, desktopUUIDs)
            else { continue }
            bindings[app.bundleID.lowercased()] = value
        }
        return bindings
    }

    private static func bindingValue(_ desktop: Int, _ uuids: [Int: String]) -> String? {
        desktop == DesktopGroup.allDesktops ? SpacesAppBindings.allDesktops : uuids[desktop]
    }
}

extension BindingsPlanner {
    /// How many apps would change desktop (or lose their assignment) going from `current` to `desired`.
    static func changeCount(from current: [String: String], to desired: [String: String]) -> Int {
        Set(current.keys).union(desired.keys).count { current[$0] != desired[$0] }
    }
}

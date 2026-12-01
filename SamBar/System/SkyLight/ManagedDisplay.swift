import Foundation

/// A display and its desktops as the WindowServer reports them.
struct ManagedDisplay: Sendable, Equatable {
    /// A display UUID, or `"Main"` when "Displays have separate Spaces" is off.
    let identifier: String
    let currentSpaceID: UInt64
    let spaces: [ManagedSpace]

    init(identifier: String, currentSpaceID: UInt64, spaces: [ManagedSpace]) {
        self.identifier = identifier
        self.currentSpaceID = currentSpaceID
        self.spaces = spaces
    }

    init?(dictionary: [String: Any]) {
        guard
            let identifier = dictionary["Display Identifier"] as? String,
            let current = dictionary["Current Space"] as? [String: Any],
            let currentID = (current["ManagedSpaceID"] as? NSNumber)?.uint64Value,
            let spaces = dictionary["Spaces"] as? [[String: Any]]
        else { return nil }
        self.identifier = identifier
        currentSpaceID = currentID
        self.spaces = spaces.compactMap(ManagedSpace.init(dictionary:))
    }
}

/// One Mission Control space.
struct ManagedSpace: Sendable, Equatable {
    enum Kind: Sendable, Equatable {
        case desktop
        case fullscreen
    }

    let id: UInt64
    /// Persistent identifier macOS uses for "Assign To Desktop" (empty for the first desktop).
    let uuid: String
    let kind: Kind

    init(id: UInt64, uuid: String, kind: Kind) {
        self.id = id
        self.uuid = uuid
        self.kind = kind
    }

    init?(dictionary: [String: Any]) {
        guard let id = (dictionary["ManagedSpaceID"] as? NSNumber)?.uint64Value else { return nil }
        self.id = id
        uuid = dictionary["uuid"] as? String ?? ""
        let desktopType = 0
        kind = (dictionary["type"] as? Int) == desktopType ? .desktop : .fullscreen
    }
}

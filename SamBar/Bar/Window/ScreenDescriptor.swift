import AppKit

/// What a bar needs to know about the screen it is on.
struct ScreenDescriptor: Sendable, Hashable {
    let displayID: CGDirectDisplayID
    let displayUUID: String?
    let isMain: Bool
    let frame: CGRect

    @MainActor
    init?(_ screen: NSScreen) {
        guard let displayID = screen.displayID else { return nil }
        self.displayID = displayID
        displayUUID = screen.displayUUID
        isMain = screen.isMainDisplay
        frame = screen.frame
    }
}

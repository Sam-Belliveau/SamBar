import AppKit

/// Matches `NSScreen`s to the display identifiers SkyLight uses for spaces.
extension NSScreen {
    var displayID: CGDirectDisplayID? {
        let key = NSDeviceDescriptionKey("NSScreenNumber")
        return (deviceDescription[key] as? NSNumber)?.uint32Value
    }

    /// The display's UUID string, as in `ManagedDisplay.identifier`.
    var displayUUID: String? {
        guard let displayID, let uuid = unsafe CGDisplayCreateUUIDFromDisplayID(displayID)?.takeRetainedValue() else {
            return nil
        }
        return CFUUIDCreateString(nil, uuid) as String?
    }

    var isMainDisplay: Bool {
        displayID == CGMainDisplayID()
    }
}

import CoreGraphics
import Foundation

/// Everything the bar knows about desktops at one moment. Immutable and
/// `Equatable`, so the UI only re-renders when something visible changed.
struct DesktopsSnapshot: Sendable, Equatable {
    static let empty = Self(displays: [], isAvailable: true)

    let displays: [DisplayDesktops]
    /// `false` when this macOS no longer exposes the private space APIs.
    let isAvailable: Bool

    var allDesktops: [Desktop] { displays.flatMap(\.desktops) }

    /// The desktops to draw on a screen. When "Displays have separate Spaces" is off
    /// macOS reports one shared display called "Main", shown on every screen.
    func desktops(forDisplayUUID uuid: String?, isMainScreen: Bool) -> [Desktop] {
        if let shared = displays.first(where: { $0.id == "Main" }) {
            return shared.desktops
        }
        if let match = displays.first(where: { $0.id == uuid }) {
            return match.desktops
        }
        return isMainScreen ? displays.first?.desktops ?? [] : []
    }

    /// Whether the screen is showing a full-screen app's space rather than a desktop.
    func showsFullScreenApp(forDisplayUUID uuid: String?, isMainScreen: Bool) -> Bool {
        let display = displays.first { $0.id == "Main" }
            ?? displays.first { $0.id == uuid }
            ?? (isMainScreen ? displays.first : nil)
        return display?.showsFullScreenApp ?? false
    }
}

/// One display's desktops in Mission Control order.
struct DisplayDesktops: Sendable, Equatable, Identifiable {
    let id: String
    let desktops: [Desktop]
    /// The display's current space belongs to a full-screen app.
    var showsFullScreenApp = false
}

/// One Mission Control desktop and the apps with windows on it.
struct Desktop: Sendable, Equatable, Identifiable {
    /// The WindowServer's space ID.
    let id: UInt64
    /// The UUID macOS uses for desktop assignments.
    let uuid: String
    /// Global Mission Control number, counted from 1 across all displays.
    let number: Int
    let isActive: Bool
    let apps: [DesktopApp]
}

/// An app as it appears on one desktop.
struct DesktopApp: Sendable, Equatable, Identifiable {
    let pid: pid_t
    let bundleID: String
    let name: String
    let bundleURL: URL?
    /// This app's windows on the desktop, frontmost first.
    let windowIDs: [CGWindowID]
    /// Higher means activated more recently; `0` if never seen activated.
    let recency: UInt64
    /// The desktop Desktop Assignments puts this app on, if any.
    let assignedDesktop: Int?
    /// On this desktop although assigned to another one.
    let isVisiting: Bool

    var id: pid_t { pid }
}

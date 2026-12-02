import CoreGraphics
import Foundation

/// Read-only bindings to SkyLight, the private WindowServer client framework.
///
/// macOS has no public API that says which desktop a window is on, so this is
/// the same source SketchyBar, yabai and AeroSpace use. Symbols are resolved at
/// runtime: if a future macOS removes one, `shared` is `nil` and the bar shows
/// a notice instead of crashing.
///
/// Only *queries* live here. Moving other apps' windows between desktops was
/// tested and is refused by the WindowServer on current macOS.
@safe
final class SkyLight: Sendable {
    typealias ConnectionFunction = @convention(c) () -> Int32
    typealias CopyDisplaySpacesFunction = @convention(c) (Int32) -> Unmanaged<CFArray>?
    typealias CopySpacesForWindowsFunction = @convention(c) (Int32, Int32, CFArray) -> Unmanaged<CFArray>?
    typealias IsOrderedInFunction = @convention(c) (Int32, UInt32, UnsafeMutablePointer<Bool>) -> Int32

    static let shared = SkyLight()

    private let connection: Int32
    private let copyDisplaySpaces: CopyDisplaySpacesFunction
    private let copySpacesForWindows: CopySpacesForWindowsFunction
    /// Optional: without it every listed window counts as shown.
    private let isOrderedInFunction: IsOrderedInFunction?

    private init?() {
        let path = "/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight"
        guard
            let handle = unsafe dlopen(path, RTLD_LAZY),
            let connect = unsafe Self.symbol("SLSMainConnectionID", in: handle, as: ConnectionFunction.self),
            let displays = unsafe Self.symbol(
                "SLSCopyManagedDisplaySpaces", in: handle, as: CopyDisplaySpacesFunction.self
            ),
            let spaces = unsafe Self.symbol(
                "SLSCopySpacesForWindows", in: handle, as: CopySpacesForWindowsFunction.self
            )
        else { return nil }
        connection = connect()
        unsafe copyDisplaySpaces = displays
        unsafe copySpacesForWindows = spaces
        let orderedIn = unsafe Self.symbol("SLSWindowIsOrderedIn", in: handle, as: IsOrderedInFunction.self)
        unsafe isOrderedInFunction = orderedIn
    }

    /// Every display with its desktops, in Mission Control order.
    func managedDisplays() -> [ManagedDisplay] {
        guard let raw = unsafe copyDisplaySpaces(connection)?.takeRetainedValue() as? [[String: Any]] else {
            return []
        }
        return raw.compactMap(ManagedDisplay.init(dictionary:))
    }

    /// The space IDs a window belongs to (several for "all desktops" windows; none when hidden).
    func spaces(of window: CGWindowID) -> [UInt64] {
        let allSpacesMask: Int32 = 0x7
        let ids = [NSNumber(value: window)] as CFArray
        let result = unsafe copySpacesForWindows(connection, allSpacesMask, ids)?.takeRetainedValue()
        return (result as? [NSNumber])?.map(\.uint64Value) ?? []
    }

    /// Whether a window is ordered in (shown, on whichever desktop it is on).
    /// Apps hide windows by ordering them out, and macOS keeps such a window tied
    /// to its last desktop, so the window list alone would still place the app there.
    /// Windows in Stage Manager's strip are ordered in.
    func isOrderedIn(_ window: CGWindowID) -> Bool {
        guard let isOrderedInFunction = unsafe isOrderedInFunction else { return true }
        var orderedIn = false
        guard unsafe isOrderedInFunction(connection, window, &orderedIn) == 0 else { return true }
        return orderedIn
    }

    private static func symbol<Function>(
        _ name: String,
        in handle: UnsafeMutableRawPointer,
        as: Function.Type
    ) -> Function? {
        guard let pointer = unsafe dlsym(handle, name) else { return nil }
        return unsafe unsafeBitCast(pointer, to: Function.self)
    }
}

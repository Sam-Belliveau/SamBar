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

    static let shared = SkyLight()

    private let connection: Int32
    private let copyDisplaySpaces: CopyDisplaySpacesFunction
    private let copySpacesForWindows: CopySpacesForWindowsFunction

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

    private static func symbol<Function>(
        _ name: String,
        in handle: UnsafeMutableRawPointer,
        as: Function.Type
    ) -> Function? {
        guard let pointer = unsafe dlsym(handle, name) else { return nil }
        return unsafe unsafeBitCast(pointer, to: Function.self)
    }
}

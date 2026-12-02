import CoreGraphics
import Foundation
import OSLog

/// Keeps SamBar's own bar windows still while the desktops slide during a swipe.
///
/// Windows that join all Spaces belong to every desktop, so during a swipe the
/// outgoing and incoming desktops each carry a copy across the screen. Instead,
/// like SketchyBar's `sticky` option, the bar windows move into a private space
/// that the WindowServer always shows above the desktops and never animates.
/// Only SamBar's own windows are touched; if a symbol is missing or the space
/// can't be shown, the bar simply keeps the normal behaviour.
@safe
@MainActor
final class StickySpace {
    private typealias ConnectionFunction = @convention(c) () -> Int32
    private typealias CreateFunction = @convention(c) (Int32, Int32, Int32) -> UInt64
    private typealias SetLevelFunction = @convention(c) (Int32, UInt64, Int32) -> Int32
    private typealias ShowFunction = @convention(c) (Int32, CFArray) -> Int32
    private typealias AddWindowsFunction = @convention(c) (Int32, UInt64, CFArray, Int32) -> Int32
    private typealias DestroyFunction = @convention(c) (Int32, UInt64) -> Int32

    private let connection: Int32
    private let addWindows: AddWindowsFunction
    private let destroySpace: DestroyFunction?
    private let space: UInt64

    init?() {
        let path = "/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight"
        guard
            let handle = unsafe dlopen(path, RTLD_LAZY),
            let connect = unsafe Self.symbol("SLSMainConnectionID", handle, as: ConnectionFunction.self),
            let create = unsafe Self.symbol("SLSSpaceCreate", handle, as: CreateFunction.self),
            let setLevel = unsafe Self.symbol("SLSSpaceSetAbsoluteLevel", handle, as: SetLevelFunction.self),
            let show = unsafe Self.symbol("SLSShowSpaces", handle, as: ShowFunction.self),
            let add = unsafe Self.symbol("SLSSpaceAddWindowsAndRemoveFromSpaces", handle, as: AddWindowsFunction.self)
        else { return nil }
        connection = connect()
        let space = create(connection, 1, 0)
        guard space != 0 else { return nil }
        _ = setLevel(connection, space, 0)
        // Its status is not a reliable signal; adopting windows below is.
        _ = show(connection, [NSNumber(value: space)] as CFArray)
        addWindows = add
        destroySpace = unsafe Self.symbol("SLSSpaceDestroy", handle, as: DestroyFunction.self)
        self.space = space
    }

    /// Removes the space when SamBar quits, so relaunches never pile up spaces
    /// in the WindowServer.
    func destroy() {
        guard let destroySpace else { return }
        _ = destroySpace(connection, space)
    }

    /// Moves `window` (one of SamBar's own) into the sticky space. If that fails
    /// the window stays an ordinary all-desktops window.
    func adopt(_ window: CGWindowID) {
        let allSpacesMask: Int32 = 0x7
        let status = addWindows(connection, space, [NSNumber(value: window)] as CFArray, allSpacesMask)
        if status != 0 {
            Logger.system.error("Could not make bar window \(window) sticky (\(status))")
        }
    }

    private static func symbol<Function>(
        _ name: String,
        _ handle: UnsafeMutableRawPointer,
        as: Function.Type
    ) -> Function? {
        guard let pointer = unsafe dlsym(handle, name) else { return nil }
        return unsafe unsafeBitCast(pointer, to: Function.self)
    }
}

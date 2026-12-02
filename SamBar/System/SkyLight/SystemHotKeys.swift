import Foundation

/// Pauses macOS's own keyboard shortcuts (Mission Control, Spotlight, …) for
/// this session's connection, so a shortcut recorder can capture a combination
/// the system would otherwise act on, such as the current "Switch to Desktop 2".
///
/// This is the same WindowServer switch other shortcut recorders use. If the
/// symbol is missing on some future macOS, recording still works for every
/// combination the system doesn't claim.
@safe
@MainActor
enum SystemHotKeys {
    private typealias ConnectionFunction = @convention(c) () -> Int32
    private typealias SetModeFunction = @convention(c) (Int32, Int32) -> Int32

    private static let enabledMode: Int32 = 0
    private static let disabledMode: Int32 = 1

    private static let setMode: ((Int32) -> Void)? = {
        let path = "/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight"
        guard
            let handle = unsafe dlopen(path, RTLD_LAZY),
            let connect = unsafe dlsym(handle, "SLSMainConnectionID"),
            let set = unsafe dlsym(handle, "SLSSetGlobalHotKeyOperatingMode")
        else { return nil }
        let connection = unsafe unsafeBitCast(connect, to: ConnectionFunction.self)()
        let function = unsafe unsafeBitCast(set, to: SetModeFunction.self)
        return { mode in _ = function(connection, mode) }
    }()

    static func setPaused(_ paused: Bool) {
        setMode?(paused ? disabledMode : enabledMode)
    }
}

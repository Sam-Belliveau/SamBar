import Carbon.HIToolbox
import OSLog

/// A system-wide keyboard shortcut.
///
/// The Carbon hot key API is still the only public way to receive a shortcut
/// while another app is active, and unlike an event tap it needs neither
/// Accessibility nor Input Monitoring access.
@safe
@MainActor
final class GlobalHotKey {
    /// "SBar", so the event handler only answers SamBar's own hot keys.
    private static let signature: OSType = 0x5342_6172
    private static var actions: [UInt32: @MainActor () -> Void] = [:]
    private static var instances: [GlobalHotKey] = []
    private static var isHandlerInstalled = false

    /// While a shortcut recorder is listening, every hot key (SamBar's and the
    /// system's) steps aside so the keystroke reaches the recorder instead.
    static var isSuspended = false {
        didSet {
            guard isSuspended != oldValue else { return }
            for hotKey in instances { hotKey.refresh() }
            SystemHotKeys.setPaused(isSuspended)
        }
    }

    private let id: UInt32
    private var combo: KeyCombo?
    private var reference: EventHotKeyRef?

    init(action: @escaping @MainActor () -> Void) {
        id = UInt32(Self.instances.count + 1)
        Self.actions[id] = action
        Self.installHandler()
        Self.instances.append(self)
    }

    /// Listens for `combo` from now on, replacing any earlier shortcut; `nil` turns it off.
    func register(_ combo: KeyCombo?) {
        self.combo = combo
        refresh()
    }

    private func refresh() {
        if let reference = unsafe reference {
            unsafe UnregisterEventHotKey(reference)
            unsafe self.reference = nil
        }
        guard let combo, !Self.isSuspended else { return }
        var registered: EventHotKeyRef?
        let status = unsafe RegisterEventHotKey(
            UInt32(combo.keyCode),
            combo.carbonModifiers,
            EventHotKeyID(signature: Self.signature, id: id),
            GetEventDispatcherTarget(),
            0,
            &registered
        )
        guard status == noErr else {
            Logger.system.error("Could not register the \(combo.label) shortcut (\(status))")
            return
        }
        unsafe reference = registered
    }

    private static func installHandler() {
        guard !isHandlerInstalled else { return }
        isHandlerInstalled = true
        var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let status = unsafe InstallEventHandler(GetEventDispatcherTarget(), hotKeyPressed, 1, &pressed, nil, nil)
        if status != noErr {
            Logger.system.error("Could not listen for shortcuts (\(status))")
        }
    }

    /// Runs the action of SamBar's hot key `id`; `false` if the key isn't SamBar's.
    fileprivate static func run(signature: OSType, id: UInt32) -> Bool {
        guard signature == Self.signature, let action = actions[id] else { return false }
        action()
        return true
    }
}

/// Carbon's callback for every hot key press in this process.
private func hotKeyPressed(_: EventHandlerCallRef?, _ event: EventRef?, _: UnsafeMutableRawPointer?) -> OSStatus {
    var hotKey = EventHotKeyID()
    let status = unsafe GetEventParameter(
        event,
        EventParamName(kEventParamDirectObject),
        EventParamType(typeEventHotKeyID),
        nil,
        MemoryLayout<EventHotKeyID>.size,
        nil,
        &hotKey
    )
    guard status == noErr else { return status }
    // Carbon delivers hot keys on the main event loop.
    let handled = MainActor.assumeIsolated {
        GlobalHotKey.run(signature: hotKey.signature, id: hotKey.id)
    }
    return handled ? noErr : OSStatus(eventNotHandledErr)
}

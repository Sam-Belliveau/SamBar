import AppKit
import SwiftUI

/// A button that shows a shortcut and records a new one when clicked.
///
/// While recording, the next key press with ⌘, ⌃ or ⌥ becomes the shortcut,
/// Escape cancels, and Delete clears it. SamBar's and the system's shortcuts are
/// paused meanwhile, so a combination already in use can be typed.
struct ShortcutRecorder: View {
    @Binding var shortcut: KeyCombo?
    @State private var monitor: Any?

    private var isRecording: Bool { monitor != nil }

    var body: some View {
        HStack(spacing: 6) {
            Button {
                isRecording ? stop() : start()
            } label: {
                Text(title)
                    .monospacedDigit()
                    .frame(minWidth: 96)
            }
            .help(isRecording ? "Type a shortcut, Esc to cancel, Delete to clear" : "Click to record a shortcut")
            if shortcut != nil, !isRecording {
                Button("Clear", systemImage: "xmark.circle.fill") { shortcut = nil }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                    .foregroundStyle(.secondary)
            }
        }
        .onDisappear(perform: stop)
    }

    private var title: String {
        if isRecording { return String(localized: "Type Shortcut…") }
        return shortcut?.label ?? String(localized: "Record Shortcut")
    }

    private func start() {
        GlobalHotKey.isSuspended = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            handle(event)
            return nil
        }
    }

    private func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        GlobalHotKey.isSuspended = false
    }

    private func handle(_ event: NSEvent) {
        let flags = event.modifierFlags.intersection([.command, .control, .option, .shift])
        switch Int(event.keyCode) {
        case 53 where flags.isEmpty:
            stop()
        case 51 where flags.isEmpty, 117 where flags.isEmpty:
            shortcut = nil
            stop()
        default:
            // Unshifted, so ⇧⌘1 is stored as "1" rather than "!".
            let typed = event.characters(byApplyingModifiers: [])?.first
            let character = typed.flatMap { $0.isASCII && !$0.isWhitespace ? $0 : nil }
            let combo = KeyCombo(keyCode: event.keyCode, modifiers: UInt64(flags.rawValue), character: character)
            guard combo.hasCommandModifier else {
                NSSound.beep()
                return
            }
            shortcut = combo
            stop()
        }
    }
}

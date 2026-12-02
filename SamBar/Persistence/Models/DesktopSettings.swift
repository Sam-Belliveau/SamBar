import Foundation
import SwiftData

/// What the desktops half of the bar shows. How it looks lives in `StyleSettings`.
@Model
final class DesktopSettings: SingletonModel {
    var createdAt = Date.now
    var tieBreaker = UUID().uuidString

    var labelStyleRaw = DesktopLabelStyle.shortcut.rawValue
    var showsEmptyDesktops = true
    var iconOrderRaw = AppIconOrder.recentlyUsed.rawValue
    /// Icons shown before the rest collapse into "⋯" (which expands on hover).
    var collapsedIconCount = 4
    var showsVisitingBadge = true
    /// Switch to a desktop when a dragged pointer rests on its pill.
    var switchesWhileDragging = true
    /// Seconds the dragged pointer must rest on a pill before switching.
    var dragSwitchDelay = 0.25

    init() {}
}

/// Typed access to options stored as raw strings. Persisting the raw value
/// (instead of the enum) lets schema migrations add options safely: a missing
/// or unrecognised value reads as the default rather than failing to decode.
extension DesktopSettings {
    var labelStyle: DesktopLabelStyle {
        get { DesktopLabelStyle(rawValue: labelStyleRaw) ?? .shortcut }
        set { labelStyleRaw = newValue.rawValue }
    }
    var iconOrder: AppIconOrder {
        get { AppIconOrder(rawValue: iconOrderRaw) ?? .recentlyUsed }
        set { iconOrderRaw = newValue.rawValue }
    }
}

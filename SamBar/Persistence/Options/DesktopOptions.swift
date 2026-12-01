/// What the text at the start of each desktop pill says.
enum DesktopLabelStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    /// The Mission Control shortcut, e.g. `⌘1`.
    case shortcut
    /// The plain desktop number.
    case number
    /// The desktop's name from Desktop Assignments, falling back to its number.
    case name
    /// Shortcut followed by name.
    case shortcutAndName

    var id: Self { self }
    var title: String {
        switch self {
        case .shortcut: "Keyboard Shortcut"
        case .number: "Number"
        case .name: "Name"
        case .shortcutAndName: "Shortcut and Name"
        }
    }
}

/// How app icons are tinted.
enum AppIconStyle: String, Codable, CaseIterable, Identifiable, Sendable {
    case color
    case monochrome
    /// Full color on the active desktop, monochrome elsewhere.
    case colorWhenActive

    var id: Self { self }
    var title: String {
        switch self {
        case .color: "Full Color"
        case .monochrome: "Monochrome"
        case .colorWhenActive: "Color on Active Desktop"
        }
    }
}

/// The order of app icons within a desktop pill.
enum AppIconOrder: String, Codable, CaseIterable, Identifiable, Sendable {
    case recentlyUsed
    case alphabetical

    var id: Self { self }
    var title: String {
        switch self {
        case .recentlyUsed: "Recently Used"
        case .alphabetical: "Alphabetical"
        }
    }
}

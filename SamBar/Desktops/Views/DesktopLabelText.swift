/// The text at the start of a desktop pill, per `DesktopLabelStyle`.
enum DesktopLabelText {
    static func make(number: Int, shortcut: KeyCombo?, name: String, style: DesktopLabelStyle) -> String {
        let shortcutText = shortcut?.label ?? String(number)
        let nameText = name.isEmpty ? String(number) : name
        switch style {
        case .shortcut: return shortcutText
        case .number: return String(number)
        case .name: return nameText
        case .shortcutAndName: return name.isEmpty ? shortcutText : "\(shortcutText) \(name)"
        }
    }
}

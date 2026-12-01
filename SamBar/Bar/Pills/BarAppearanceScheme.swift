import SwiftUI

extension BarAppearance {
    /// The SwiftUI color scheme matching this appearance; `nil` follows the system.
    var colorScheme: ColorScheme? {
        switch self {
        case .automatic: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Renders bar content in the bar's appearance, so text colors and materials
/// resolve the same in the bar windows and in the settings previews.
struct BarColorScheme: ViewModifier {
    @Environment(StyleSettings.self) private var style
    @Environment(\.colorScheme) private var inherited

    func body(content: Content) -> some View {
        content.environment(\.colorScheme, style.appearance.colorScheme ?? inherited)
    }
}

extension View {
    func barColorScheme() -> some View {
        modifier(BarColorScheme())
    }
}

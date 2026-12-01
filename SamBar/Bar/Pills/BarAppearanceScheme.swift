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

/// Renders bar content in the bar's appearance and as an active window, so
/// text colors and materials resolve the same in the bar windows and in the
/// settings previews, and as vividly as the Dock's.
struct BarColorScheme: ViewModifier {
    @Environment(StyleSettings.self) private var style
    @Environment(\.colorScheme) private var inherited

    func body(content: Content) -> some View {
        content
            .environment(\.colorScheme, style.appearance.colorScheme ?? inherited)
            // The bar windows never become key, which would otherwise draw every
            // material in its subdued inactive-window style. The Dock is always active.
            .environment(\.controlActiveState, .key)
    }
}

extension View {
    func barColorScheme() -> some View {
        modifier(BarColorScheme())
    }
}

import SwiftUI

/// The bar is always dark: light text on dark pills reads far better at the
/// bottom of the screen. Bar content and settings previews both render through
/// this, so they resolve colors identically.
struct BarColorScheme: ViewModifier {
    func body(content: Content) -> some View {
        content.environment(\.colorScheme, .dark)
    }
}

extension View {
    func barColorScheme() -> some View {
        modifier(BarColorScheme())
    }
}

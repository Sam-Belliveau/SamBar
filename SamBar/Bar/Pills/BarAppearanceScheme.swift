import SwiftUI

/// The bar is always dark: light text on glass reads far better at the bottom
/// of the screen than dark text on light glass. Bar content, settings previews
/// and the Material Lab all render through this, so they resolve colors and
/// materials identically.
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

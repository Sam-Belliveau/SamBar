import SwiftUI

/// Makes a whole pill a button: it dims while pressed and runs `action` when
/// the click is released inside it, like a standard button.
///
/// Press and tap are one gesture on one view. A separate press gesture inside
/// the pill would win over a tap gesture outside it, so the pill would animate
/// but never act. Controls inside the pill (app icons, "⋯") keep their own taps.
private struct PillAction: ViewModifier {
    let action: @MainActor () -> Void

    @GestureState private var isPressed = false
    @State private var size = CGSize.zero

    func body(content: Content) -> some View {
        content
            .brightness(isPressed ? -0.08 : 0)
            .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($isPressed) { _, pressed, _ in pressed = true }
                    .onEnded { value in
                        if CGRect(origin: .zero, size: size).contains(value.location) { action() }
                    }
            )
    }
}

extension View {
    func pillAction(_ action: @escaping @MainActor () -> Void) -> some View {
        modifier(PillAction(action: action))
    }
}

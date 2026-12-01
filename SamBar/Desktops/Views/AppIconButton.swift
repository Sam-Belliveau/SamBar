import SwiftUI

/// An app icon in a desktop pill, with the red "visiting" dot when the app's
/// window belongs on another desktop.
struct AppIconButton: View {
    let app: DesktopApp
    let desktop: Desktop

    @Environment(DesktopSettings.self) private var settings
    @Environment(\.barActions) private var actions
    @State private var isHovered = false

    var body: some View {
        let size = settings.iconSize
        AppIconView(bundleURL: app.bundleURL, size: size)
            .grayscale(isMonochrome ? 1 : 0)
            .overlay(alignment: .topTrailing) {
                if app.isVisiting && settings.showsVisitingBadge {
                    VisitingBadge(diameter: size * 0.32, colorHex: settings.visitingBadgeHex)
                }
            }
            .scaleEffect(isHovered ? 1.12 : 1)
            .animation(.snappy(duration: 0.15), value: isHovered)
            .onHover { isHovered = $0 }
            .onTapGesture { actions.focusApp(app, desktop) }
            .help(helpText)
    }

    private var isMonochrome: Bool {
        switch settings.iconStyle {
        case .color: false
        case .monochrome: true
        case .colorWhenActive: !desktop.isActive
        }
    }

    private var helpText: String {
        guard app.isVisiting, let home = app.assignedDesktop else { return app.name }
        return "\(app.name) — belongs on Desktop \(home)"
    }
}

/// The small dot marking a visiting window. It sits inside the icon's top-right
/// corner rather than overhanging it, so large icons can't push it off the bar.
struct VisitingBadge: View {
    let diameter: CGFloat
    let colorHex: String

    var body: some View {
        Circle()
            .fill(HexColor.color(colorHex))
            .overlay { Circle().stroke(.black.opacity(0.35), lineWidth: 0.5) }
            .frame(width: diameter, height: diameter)
            .offset(x: diameter * 0.2)
    }
}

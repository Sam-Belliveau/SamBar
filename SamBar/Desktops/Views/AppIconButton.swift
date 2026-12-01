import SwiftUI

/// An app icon in a desktop pill, with the red "visiting" dot when the app's
/// window belongs on another desktop.
struct AppIconButton: View {
    let app: DesktopApp
    let desktop: Desktop

    @Environment(DesktopSettings.self) private var settings
    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Environment(\.barActions) private var actions
    @State private var isHovered = false

    var body: some View {
        let size = metrics.iconSize
        AppIconView(bundleURL: app.bundleURL, size: size, fitsArtwork: true)
            .grayscale(isMonochrome ? 1 : 0)
            .overlay(alignment: .topTrailing) {
                if app.isVisiting && settings.showsVisitingBadge {
                    VisitingBadge(diameter: size * 0.32, colorHex: style.badgeHex)
                }
            }
            .scaleEffect(isHovered ? 1.12 : 1)
            .animation(.snappy(duration: 0.15), value: isHovered)
            .onHover { isHovered = $0 }
            .padding(.horizontal, metrics.iconInset)
            .onTapGesture { actions.focusApp(app, desktop) }
            .help(helpText)
    }

    private var isMonochrome: Bool {
        switch style.iconStyle {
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
/// corner rather than overhanging it, so it can never be clipped by the pill.
struct VisitingBadge: View {
    let diameter: CGFloat
    let colorHex: String

    var body: some View {
        Circle()
            .fill(HexColor.color(colorHex))
            .overlay { Circle().stroke(.black.opacity(0.35), lineWidth: 0.5) }
            .frame(width: diameter, height: diameter)
    }
}

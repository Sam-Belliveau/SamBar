import AppKit
import SwiftUI

/// An app icon in a desktop pill, with the red "visiting" dot when the app's
/// window belongs on another desktop. The pill decides when it is hovered and
/// handles its clicks, so the icon's target reaches halfway to its neighbours.
/// While Shift is held over it, a red outline warns that a click closes its window.
struct AppIconButton: View {
    let app: DesktopApp
    let desktop: Desktop
    let isHovered: Bool
    let isMarkedForClosing: Bool

    @Environment(DesktopSettings.self) private var settings
    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Environment(\.barActions) private var actions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Apple's minimum click target on macOS.
    private let minimumTarget: CGFloat = 20

    var body: some View {
        let size = metrics.iconSize
        AppIconView(bundleURL: app.bundleURL, size: size, fitsArtwork: true)
            .grayscale(isMonochrome ? 1 : 0)
            .overlay(alignment: .topTrailing) {
                if app.isVisiting && settings.showsVisitingBadge {
                    VisitingBadge(diameter: size * 0.32, colorHex: style.badgeHex)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: size * 0.25, style: .continuous)
                    .strokeBorder(Color(nsColor: .systemRed), lineWidth: 2)
                    .padding(-2)
                    .opacity(isMarkedForClosing ? 1 : 0)
                    .animation(.easeOut(duration: 0.12), value: isMarkedForClosing)
            }
            // Hover feedback: a zoom (from the bezel in notch placement, so the icon
            // rises out of it), or just a brightening with Reduce Motion on.
            .scaleEffect(
                isHovered && !reduceMotion ? 1 + style.iconHoverGrowth.clamped(to: 0...0.3) : 1,
                anchor: metrics.isNotch ? .bottom : .center
            )
            .brightness(isHovered && reduceMotion ? 0.1 : 0)
            .animation(BarTransitions.hoverSpring, value: isHovered)
            .padding(.horizontal, metrics.iconInset)
            .frame(minWidth: minimumTarget, minHeight: minimumTarget)
            .help(helpText)
            .accessibilityElement()
            .accessibilityLabel(app.name)
            .accessibilityValue(app.isVisiting ? helpText : "")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { actions.focusApp(app, desktop) }
            .accessibilityAction(named: "Close Window") { actions.closeWindow(app) }
            .barContextMenu {
                Button("Show \(app.name)") { actions.focusApp(app, desktop) }
                Button("Close Window") { actions.closeWindow(app) }
                if let url = app.bundleURL {
                    Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([url]) }
                }
            }
    }

    private var isMonochrome: Bool {
        switch style.iconStyle {
        case .color: false
        case .monochrome: true
        case .colorWhenActive: !desktop.isActive
        }
    }

    private var helpText: String {
        if isMarkedForClosing { return "Close \(app.name) window" }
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

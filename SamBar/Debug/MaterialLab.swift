#if DEBUG
import AppKit
import SwiftUI

/// Debug-only test bench for pill materials, opened from the bar's menu.
///
/// Shows every material on a real desktop pill over the user's wallpaper, in
/// dark and light appearance and at twice the size, so materials can be
/// compared side by side (and captured, since it is SamBar's own window).
@MainActor
enum MaterialLab {
    private static var window: NSWindow?

    static func show(content: some View) {
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 1120, height: 520),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Material Lab"
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: content)
        window.center()
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        self.window = window
    }
}

struct MaterialLabView: View {
    @Environment(StyleSettings.self) private var style
    @State private var wallpaper: CGImage?

    var body: some View {
        ZStack {
            if let wallpaper {
                Image(decorative: wallpaper, scale: 1).resizable().scaledToFill()
            }
            VStack(alignment: .leading, spacing: 18) {
                row("Dark", scheme: .dark)
                row("Light", scheme: .light)
                row("Dark, 2× size", scheme: .dark, scale: 2)
                row("Light, 2× size", scheme: .light, scale: 2)
            }
            .padding(20)
        }
        .frame(width: 1120, height: 520)
        .clipped()
        .environment(\.barActions, BarActions())
        .task { wallpaper = await WallpaperThumbnail.shared.image() }
    }

    private func row(_ title: String, scheme: ColorScheme, scale: CGFloat = 1) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption.bold()).foregroundStyle(.white).shadow(radius: 2)
            HStack(spacing: 14) {
                ForEach(materials(scale: scale)) { material in
                    SampleDesktopPill()
                        .environment(
                            \.pillStyleOverride,
                            PillStyleOverride(material: material, blursWithinWindow: true)
                        )
                        .environment(\.barMetrics, metrics(scale: scale))
                        .environment(\.colorScheme, scheme)
                }
            }
        }
    }

    private func materials(scale: CGFloat) -> [PillMaterial] {
        scale > 1 ? [.glass, .clearGlass, .vibrant] : PillMaterial.allCases
    }

    private func metrics(scale: CGFloat) -> BarMetrics {
        let base = BarMetrics(style: style)
        return BarMetrics(
            isNotch: base.isNotch,
            contentHeight: base.contentHeight * scale,
            horizontalPadding: base.horizontalPadding * scale,
            verticalPadding: base.verticalPadding * scale,
            spacing: base.spacing,
            cornerRadius: base.cornerRadius * scale,
            iconSize: base.iconSize * scale,
            iconInset: base.iconInset,
            textInset: base.textInset
        )
    }
}
#endif

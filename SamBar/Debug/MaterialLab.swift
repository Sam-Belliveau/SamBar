#if DEBUG
import AppKit
import SwiftUI

/// Debug-only test bench for the pill glass, opened from Window → Material Lab.
///
/// Shows a real desktop pill over the user's wallpaper in each material at
/// each frost, in the bar's dark appearance, at bar size and at twice the size,
/// so they can be compared side by side (and captured, since it is SamBar's own
/// window).
@MainActor
enum MaterialLab {
    private static var window: NSWindow?

    static func show(content: some View) {
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 1120, height: 860),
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
                ForEach(PillMaterial.allCases) { material in
                    row("\(material.title), bar size", material: material, scale: 1)
                    row("\(material.title), 2× size", material: material, scale: 2)
                }
                ForEach(PillMaterial.allCases) { material in
                    row("\(material.title) over white, 2× size", material: material, scale: 2)
                        .padding(.vertical, 28)
                        .padding(.horizontal, 8)
                        .background(.white)
                }
            }
            .padding(20)
        }
        .frame(width: 1120, height: 860)
        .clipped()
        .environment(\.barActions, BarActions())
        .task { wallpaper = await WallpaperThumbnail.shared.image() }
    }

    private func row(_ title: String, material: PillMaterial, scale: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption.bold()).foregroundStyle(.white).shadow(radius: 2)
            HStack(spacing: 14) {
                ForEach(GlassFrost.allCases) { frost in
                    SampleDesktopPill()
                        .environment(
                            \.pillStyleOverride,
                            PillStyleOverride(
                                material: material,
                                frost: frost,
                                samplesWindowContent: true
                            )
                        )
                        .environment(\.barMetrics, metrics(scale: scale))
                        .barColorScheme()
                }
            }
        }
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
            visibleHeight: base.visibleHeight * scale
        )
    }
}
#endif

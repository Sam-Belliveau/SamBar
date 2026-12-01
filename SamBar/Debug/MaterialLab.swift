#if DEBUG
import AppKit
import SwiftUI

/// Debug-only test bench for the pill glass, opened from Window → Material Lab.
///
/// Shows real desktop pills in each glass tone, at several blurs and
/// refractions, side by side, over
/// white and over a dark photo, in the bar's dark appearance, so they can be
/// compared (and captured, since it is SamBar's own window).
@MainActor
enum MaterialLab {
    private static var window: NSWindow?

    static func show(content: some View) {
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 1120, height: 960),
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

    private struct Candidate: Hashable {
        let tone: GlassTone
        let blur: Double
        var name: String { "\(tone.title), \(blur.formatted()) pt blur" }
    }

    private static let candidates = GlassTone.allCases.flatMap { tone in
        [0.0, 2.5, GlassTone.appKitBlur].map { Candidate(tone: tone, blur: $0) }
    }

    private static let refractions = [0.5, 1, 1.5]

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
            GridRow {
                Text("")
                ForEach(Self.refractions, id: \.self) { refraction in
                    Text("Refraction \(Int(refraction * 100))%").font(.caption.bold()).padding(6)
                }
            }
            ForEach(Self.candidates, id: \.self) { candidate in
                GridRow {
                    Text(candidate.name).font(.caption.bold()).frame(width: 140, alignment: .leading).padding(6)
                    ForEach(Self.refractions, id: \.self) { refraction in
                        cell(candidate, refraction: refraction)
                    }
                }
            }
        }
        .frame(width: 1120, height: 960, alignment: .topLeading)
        .environment(\.barActions, BarActions())
        .task { wallpaper = await WallpaperThumbnail.shared.image() }
    }

    /// A pill straddling white and a dark photo, as over a window and a video.
    private func cell(_ candidate: Candidate, refraction: Double) -> some View {
        ZStack {
            HStack(spacing: 0) {
                Color.white.frame(width: 160)
                Group {
                    if let wallpaper {
                        Image(decorative: wallpaper, scale: 1)
                            .resizable()
                            .scaledToFill()
                            .brightness(-0.3)
                    } else {
                        Color(white: 0.15)
                    }
                }
                .frame(width: 160, height: 150)
                .clipped()
            }
            SampleDesktopPill()
                .environment(\.pillStyleOverride, PillStyleOverride(
                    tone: candidate.tone,
                    blur: candidate.blur,
                    refraction: refraction,
                    samplesWindowContent: true
                ))
                .environment(\.barMetrics, metrics(scale: 1.5))
                .barColorScheme()
        }
        .frame(width: 320, height: 150)
        .clipped()
    }

    private func metrics(scale: CGFloat) -> BarMetrics {
        let base = BarMetrics(style: style)
        return BarMetrics(
            isNotch: base.isNotch,
            contentHeight: base.contentHeight * scale,
            horizontalPadding: base.horizontalPadding * scale,
            verticalPadding: base.verticalPadding * scale,
            bottomPadding: base.bottomPadding * scale,
            spacing: base.spacing,
            cornerRadius: base.cornerRadius * scale,
            iconSize: base.iconSize * scale,
            iconInset: base.iconInset,
            visibleHeight: base.visibleHeight * scale
        )
    }
}
#endif

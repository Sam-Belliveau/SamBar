#if DEBUG
import AppKit
import SwiftUI

/// Debug-only test bench for the pill glass, opened from Window → Material Lab.
///
/// Shows real desktop pills with candidate glass settings side by side, over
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
        let name: String
        let recipe: FrostRecipe?
    }

    private struct Column: Hashable {
        let name: String
        let material: PillMaterial
        /// Refraction and reach; nil for the saved ones.
        let refraction: Double?
        let reach: Double?
    }

    private static let candidates = GlassFrost.allCases.map { Candidate(name: $0.title, recipe: $0.recipe) }

    private var columns: [Column] {
        [
            Column(name: "Liquid Glass, saved refraction", material: .glass, refraction: nil, reach: nil),
            Column(name: "Liquid Glass, 300% / 150%", material: .glass, refraction: 3, reach: 1.5),
            Column(name: "Clear Glass, saved refraction", material: .clearGlass, refraction: nil, reach: nil),
        ]
    }

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 0, verticalSpacing: 0) {
            GridRow {
                Text("")
                ForEach(columns, id: \.self) { column in
                    Text(column.name).font(.caption.bold()).padding(6)
                }
            }
            ForEach(Self.candidates, id: \.self) { candidate in
                GridRow {
                    Text(candidate.name).font(.caption.bold()).frame(width: 140, alignment: .leading).padding(6)
                    ForEach(columns, id: \.self) { column in
                        cell(candidate, column)
                    }
                }
            }
        }
        .frame(width: 1120, height: 960, alignment: .topLeading)
        .environment(\.barActions, BarActions())
        .task { wallpaper = await WallpaperThumbnail.shared.image() }
    }

    /// A pill straddling white and a dark photo, as over a window and a video.
    private func cell(_ candidate: Candidate, _ column: Column) -> some View {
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
                    material: column.material,
                    glass: GlassOptions(
                        refraction: column.refraction ?? style.glassRefraction,
                        reach: column.reach ?? style.glassRefractionReach,
                        tuning: candidate.recipe?.tuning ?? GlassTuning()
                    ),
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
            spacing: base.spacing,
            cornerRadius: base.cornerRadius * scale,
            iconSize: base.iconSize * scale,
            iconInset: base.iconInset,
            visibleHeight: base.visibleHeight * scale
        )
    }
}
#endif

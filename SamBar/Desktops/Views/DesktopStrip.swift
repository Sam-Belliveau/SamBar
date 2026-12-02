import SwiftData
import SwiftUI

/// The row of desktop pills for one screen.
///
/// The strip claims only its *collapsed* width, so expanding a desktop's icons
/// never pushes the calendar around. An expanded pill that would run past that
/// width slides the whole strip left until it fits, and whatever is pushed out
/// of the frame fades away at the edge rather than overlapping the calendar.
struct DesktopStrip: View {
    let desktops: [Desktop]

    @Environment(DesktopSettings.self) private var settings
    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics
    @Query private var groups: [DesktopGroup]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var expandedID: Desktop.ID?
    @State private var collapsedWidth: CGFloat?
    @State private var expandedPillMaxX: CGFloat = 0

    nonisolated private static let space = "DesktopStrip"

    var body: some View {
        let names = Dictionary(groups.map { ($0.desktopNumber, $0.name) }) { first, _ in first }
        GlassEffectContainer(spacing: metrics.spacing / 2) {
            HStack(alignment: .bottom, spacing: metrics.spacing) {
                ForEach(visibleDesktops) { desktop in
                    pill(for: desktop, name: names[desktop.number] ?? "")
                        .transition(BarTransitions.fade)
                }
            }
            .coordinateSpace(.named(Self.space))
        }
        .fixedSize()
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            if expandedID == nil { collapsedWidth = width }
        }
        .offset(x: scrollOffset)
        .frame(width: expandedID == nil ? nil : collapsedWidth, alignment: .leading)
        .mask {
            // Reaches past the strip where it isn't fading, so hovered pills can grow.
            EdgeFadeMask(leading: scrollOffset < 0, trailing: expandedID != nil)
                .padding(.top, -metrics.hoverHeadroom)
                .padding(.leading, scrollOffset < 0 ? 0 : -metrics.spacing)
                .padding(.trailing, expandedID != nil ? 0 : -metrics.spacing)
        }
        .animation(reduceMotion ? nil : .smooth(duration: style.animationDuration), value: scrollOffset)
    }

    private func pill(for desktop: Desktop, name: String) -> some View {
        DesktopPill(desktop: desktop, name: name, isExpanded: expandedID == desktop.id) { expanded in
            setExpanded(expanded ? desktop.id : nil, from: desktop.id)
        }
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(Self.space)).maxX } action: { maxX in
            if expandedID == desktop.id { expandedPillMaxX = maxX }
        }
    }

    /// How far the strip slides left so the expanded pill's right edge stays visible.
    private var scrollOffset: CGFloat {
        guard expandedID != nil, let collapsedWidth else { return 0 }
        return -max(0, expandedPillMaxX - collapsedWidth)
    }

    private func setExpanded(_ id: Desktop.ID?, from source: Desktop.ID) {
        // Collapsing only applies to the desktop that is expanded.
        guard id != nil || expandedID == source, id != expandedID else { return }
        withAnimation(.smooth(duration: style.animationDuration)) { expandedID = id }
    }

    private var visibleDesktops: [Desktop] {
        guard !settings.showsEmptyDesktops else { return desktops }
        return desktops.filter { $0.isActive || !$0.apps.isEmpty }
    }
}

import SwiftUI

/// One desktop: its label, then the icons of the apps on it.
/// Clicking the pill switches to the desktop; clicking an icon focuses that app.
///
/// With stacked pills on, the label sits in its own inner pill at the left end,
/// as in the original SketchyBar layout — including on empty desktops. Extra
/// icons collapse into "⋯", which expands while the pointer is over it.
struct DesktopPill: View {
    let desktop: Desktop
    let name: String
    let isExpanded: Bool
    let setExpanded: @MainActor (Bool) -> Void

    @Environment(DesktopSettings.self) private var settings
    @Environment(StyleSettings.self) private var style
    @Environment(DesktopsModel.self) private var model
    @Environment(\.barMetrics) private var metrics
    @Environment(\.barActions) private var actions
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        content
            .onTapGesture { actions.showDesktop(desktop) }
            .onHover { hovering in
                if !hovering && isExpanded { setExpanded(false) }
            }
            .help(title)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(title)
            .accessibilityAddTraits(desktop.isActive ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { actions.showDesktop(desktop) }
            .barContextMenu {
                Button("Show \(title)") { actions.showDesktop(desktop) }
                Button("Edit Desktop Assignments…") { actions.openSettings(.desktops) }
            }
    }

    private var title: String {
        name.isEmpty ? "Desktop \(desktop.number)" : name
    }

    @ViewBuilder private var content: some View {
        let isActive = desktop.isActive
        if style.stacksInnerPills {
            HStack(spacing: metrics.horizontalPadding) {
                labelText.innerPill(highlighted: isActive)
                if !desktop.apps.isEmpty {
                    HStack(spacing: metrics.horizontalPadding) { icons }.pillBand()
                }
            }
            .pill(highlighted: isActive, padded: desktop.apps.isEmpty ? [] : .trailing)
        } else {
            HStack(spacing: metrics.horizontalPadding) {
                labelText
                icons
            }
            .pillBand()
            .pill(highlighted: isActive)
        }
    }

    private var labelText: some View {
        Text(label)
            .barText(.primary, font: style.labelFont)
            .fixedSize()
    }

    @ViewBuilder private var icons: some View {
        let apps = orderedApps
        let collapsed = IconCollapse.visibleCount(total: apps.count, limit: settings.collapsedIconCount)
        let shown = isExpanded ? apps.count : collapsed
        ForEach(Array(apps.prefix(shown).enumerated()), id: \.element.id) { index, app in
            AppIconButton(app: app, desktop: desktop)
                .transition(index >= collapsed && !reduceMotion ? Self.revealed : Self.permanent)
        }
        if shown < apps.count {
            MoreIcon(hiddenCount: apps.count - shown) { setExpanded(true) }
        }
    }

    /// Icons beyond the collapse limit slide in and out; the rest just stay put.
    private static var revealed: AnyTransition { AnyTransition(BarTransitions.revealedIcon) }
    private static var permanent: AnyTransition { AnyTransition(IdentityTransition()) }

    private var label: String {
        DesktopLabelText.make(
            number: desktop.number,
            shortcut: model.shortcuts[desktop.number],
            name: name,
            style: settings.labelStyle
        )
    }

    private var orderedApps: [DesktopApp] {
        switch settings.iconOrder {
        case .recentlyUsed:
            desktop.apps.sorted { ($0.recency, $1.name) > ($1.recency, $0.name) }
        case .alphabetical:
            desktop.apps.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
    }
}

/// The "⋯" standing in for collapsed icons; hovering or clicking it expands the desktop.
private struct MoreIcon: View {
    let hiddenCount: Int
    let expand: @MainActor () -> Void

    @Environment(StyleSettings.self) private var style
    @Environment(\.barMetrics) private var metrics

    var body: some View {
        Image(systemName: "ellipsis")
            .font(style.labelFont.font)
            .foregroundStyle(.secondary)
            .frame(width: metrics.iconSize, height: metrics.iconSize)
            .padding(.horizontal, metrics.iconInset)
            .contentShape(Rectangle())
            .onHover { hovering in
                if hovering { expand() }
            }
            .onTapGesture(perform: expand)
            .help("\(hiddenCount) more")
            .accessibilityElement()
            .accessibilityLabel("\(hiddenCount) more apps")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { expand() }
    }
}

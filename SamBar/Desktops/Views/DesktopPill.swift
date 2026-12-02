import SwiftUI

/// One desktop: its label, then the icons of the apps on it.
///
/// The whole pill is one target area split between its parts: wherever the
/// pointer is, the nearest part (label, an icon, or "⋯") is hovered, and a click
/// goes to it. The label switches to the desktop and an icon focuses its app,
/// so even the padding around an icon is a generous click target. Holding Shift
/// outlines the hovered icon in red, and a Shift-click closes its window.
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
    @Environment(DragSwitcher.self) private var dragSwitcher
    @Environment(ModifierKeys.self) private var modifierKeys
    @Environment(\.barDisplayID) private var displayID
    @State private var targetFrames: [Target: CGRect] = [:]
    @State private var hovered: Target?

    /// A part of the pill that can be hovered and clicked.
    enum Target: Hashable {
        case label
        case app(pid_t)
        case more
    }

    nonisolated private static let space = "DesktopPill"

    var body: some View {
        content
            .coordinateSpace(.named(Self.space))
            .onContinuousHover { phase in
                switch phase {
                case let .active(point): hover(nearestTarget(to: point))
                case .ended: endHover()
                }
            }
            .pillAction(at: activate)
            .environment(\.pillIsTargeted, dragSwitcher.target == desktop.id)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { frame in
                dragSwitcher.setFrame(frame, for: desktop.id, on: displayID)
            }
            .onDisappear { dragSwitcher.setFrame(nil, for: desktop.id, on: displayID) }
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
                measured(labelText.innerPill(), as: .label)
                if !desktop.apps.isEmpty {
                    HStack(spacing: metrics.horizontalPadding) { icons }.pillBand()
                }
            }
            .pill(highlighted: isActive, padded: desktop.apps.isEmpty ? [] : .trailing)
        } else {
            HStack(spacing: metrics.horizontalPadding) {
                measured(labelText, as: .label)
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
        let collapsed = collapsedCount
        let shown = shownApps
        ForEach(Array(shown.enumerated()), id: \.element.id) { index, app in
            let isHovered = hovered == .app(app.pid)
            measured(
                AppIconButton(
                    app: app,
                    desktop: desktop,
                    isHovered: isHovered,
                    isMarkedForClosing: isHovered && modifierKeys.isShiftOnly
                ),
                as: .app(app.pid)
            )
                .transition(index >= collapsed && !reduceMotion ? Self.revealed : Self.permanent)
        }
        if shown.count < apps.count {
            measured(MoreIcon(hiddenCount: apps.count - shown.count) { setExpanded(true) }, as: .more)
        }
    }

    private var collapsedCount: Int {
        IconCollapse.visibleCount(total: desktop.apps.count, limit: settings.collapsedIconCount)
    }

    private var shownApps: ArraySlice<DesktopApp> {
        orderedApps.prefix(isExpanded ? desktop.apps.count : collapsedCount)
    }

    // MARK: Nearest-part hover and click

    private func measured(_ view: some View, as target: Target) -> some View {
        view.onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { frame in
            targetFrames[target] = frame
        }
    }

    private func nearestTarget(to point: CGPoint) -> Target {
        var current: [Target] = [.label] + shownApps.map { .app($0.pid) }
        if shownApps.count < desktop.apps.count { current.append(.more) }
        let measuredTargets = current.compactMap { target in targetFrames[target].map { (target, $0) } }
        return NearestTarget.find(x: point.x, among: measuredTargets) ?? .label
    }

    private func hover(_ target: Target) {
        modifierKeys.refresh()
        if hovered != target { hovered = target }
        if target == .more { setExpanded(true) }
    }

    private func endHover() {
        hovered = nil
        if isExpanded { setExpanded(false) }
    }

    private func activate(at point: CGPoint) {
        switch nearestTarget(to: point) {
        case .label:
            actions.showDesktop(desktop)
        case let .app(pid):
            guard let app = desktop.apps.first(where: { $0.pid == pid }) else { return }
            if ModifierKeys.isShiftOnly(NSEvent.modifierFlags) {
                actions.closeWindow(app)
            } else {
                actions.focusApp(app, desktop)
            }
        case .more:
            setExpanded(true)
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

/// The "⋯" standing in for collapsed icons; the desktop expands when the pointer
/// reaches it (see `DesktopPill.hover`).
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
            .help("\(hiddenCount) more")
            .accessibilityElement()
            .accessibilityLabel("\(hiddenCount) more apps")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { expand() }
    }
}

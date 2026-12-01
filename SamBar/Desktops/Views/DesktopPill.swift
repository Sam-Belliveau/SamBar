import SwiftUI

/// One desktop: its label followed by the icons of the apps on it.
/// Clicking the pill switches to the desktop; clicking an icon focuses that app.
///
/// With stacked pills on, the label sits in its own inner pill at the left end
/// of the desktop pill, as in the original SketchyBar layout. Desktops with many
/// apps collapse the extras into "⋯", which expands while the pointer is over it.
struct DesktopPill: View {
    let desktop: Desktop
    let name: String

    @Environment(DesktopSettings.self) private var settings
    @Environment(StyleSettings.self) private var style
    @Environment(DesktopsModel.self) private var model
    @Environment(\.barActions) private var actions
    @State private var isExpanded = false

    var body: some View {
        content
            .onTapGesture { actions.showDesktop(desktop) }
            .onHover { hovering in
                if !hovering { setExpanded(false) }
            }
            .help(name.isEmpty ? "Desktop \(desktop.number)" : name)
    }

    @ViewBuilder private var content: some View {
        let isActive = desktop.isActive
        if desktop.apps.isEmpty {
            labelText.pill(highlighted: isActive)
        } else if style.stacksInnerPills {
            HStack(spacing: settings.iconSpacing) {
                labelText.innerPill(highlighted: isActive)
                    .padding(.trailing, settings.iconSpacing)
                icons
            }
            .pill(highlighted: isActive, padded: .trailing)
        } else {
            HStack(spacing: settings.iconSpacing) {
                labelText.padding(.trailing, settings.iconSpacing)
                icons
            }
            .pill(highlighted: isActive)
        }
    }

    private var labelText: some View {
        Text(label)
            .font(settings.labelFont.font)
            .foregroundStyle(HexColor.color(style.primaryTextHex))
    }

    @ViewBuilder private var icons: some View {
        let apps = orderedApps
        let collapsed = IconCollapse.visibleCount(total: apps.count, limit: settings.collapsedIconCount)
        let shown = isExpanded ? apps.count : collapsed
        ForEach(apps.prefix(shown)) { app in
            AppIconButton(app: app, desktop: desktop)
                .transition(.scale(scale: 0.4))
        }
        if shown < apps.count {
            Image(systemName: "ellipsis")
                .font(settings.labelFont.font)
                .foregroundStyle(HexColor.color(style.secondaryTextHex))
                .frame(height: settings.iconSize)
                .contentShape(Rectangle())
                .onHover { hovering in
                    if hovering { setExpanded(true) }
                }
                .help("\(apps.count - shown) more")
        }
    }

    private func setExpanded(_ expanded: Bool) {
        guard expanded != isExpanded else { return }
        withAnimation(.smooth(duration: style.animationDuration)) { isExpanded = expanded }
    }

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

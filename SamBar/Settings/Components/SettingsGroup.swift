import SwiftUI

/// A titled card of settings whose header collapses it. Opening slides the card
/// down from under the header; closing slides it back up. Groups start
/// expanded (except Advanced ones) and reset whenever the page is shown again.
struct SettingsGroup<Content: View, Accessory: View>: View {
    private let title: String
    private let icon: SettingIcon
    private let footer: String?
    private let accessory: Accessory
    private let content: Content
    @State private var isExpanded: Bool

    init(
        _ title: String,
        systemImage: String,
        footer: String? = nil,
        startsExpanded: Bool = true,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() },
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        icon = .symbol(systemImage)
        self.footer = footer
        self.accessory = accessory()
        self.content = content()
        _isExpanded = State(initialValue: startsExpanded)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            SettingsGroupHeader(title: title, icon: icon, isExpanded: $isExpanded) { accessory }
                .zIndex(1)
            if isExpanded {
                VStack(alignment: .leading, spacing: 6) {
                    SettingsCard { content }
                    if let footer {
                        Text(footer)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 12)
                    }
                }
                .transition(Self.slide)
            }
        }
        .clipped()
    }

    /// Slides out from under the header, fading as it goes.
    private static var slide: AnyTransition {
        AnyTransition(MoveTransition(edge: .top).combined(with: OpacityTransition()))
    }
}

/// A group title with its icon, a rule and a chevron. Clicking anywhere on the
/// title, the rule or the chevron toggles the group; an accessory (such as a
/// desktop's name field) sits between title and rule and stays interactive.
struct SettingsGroupHeader<Accessory: View>: View {
    let title: String
    let icon: SettingIcon
    @Binding var isExpanded: Bool
    @ViewBuilder let accessory: Accessory

    var body: some View {
        HStack(spacing: 8) {
            Label(title, icon: icon)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)
                .contentShape(Rectangle())
                .onTapGesture(perform: toggle)
            accessory
            HeaderRule()
                .frame(minHeight: 24)
                .contentShape(Rectangle())
                .onTapGesture(perform: toggle)
            DisclosureChevron(isExpanded: isExpanded, toggle: toggle)
        }
        .padding(.horizontal, 4)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(named: isExpanded ? "Collapse" : "Expand", toggle)
    }

    private func toggle() {
        withAnimation(.smooth(duration: 0.3)) { isExpanded.toggle() }
    }
}

/// The chevron at the right end of a collapsible header: points right when
/// closed, down when open. Clicking it toggles, like clicking the title.
struct DisclosureChevron: View {
    let isExpanded: Bool
    let toggle: @MainActor () -> Void

    var body: some View {
        Button(action: toggle) {
            Image(systemName: "chevron.right")
                .font(.callout.weight(.semibold))
                .foregroundStyle(.secondary)
                .rotationEffect(.degrees(isExpanded ? 90 : 0))
                .frame(width: 20, height: 20)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusEffectDisabled()
        .accessibilityLabel(isExpanded ? "Collapse" : "Expand")
    }
}

/// The hairline running from a header's title to its chevron, tying the two together.
struct HeaderRule: View {
    var body: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.12))
            .frame(maxWidth: .infinity)
            .frame(height: 1)
            .padding(.horizontal, 4)
    }
}

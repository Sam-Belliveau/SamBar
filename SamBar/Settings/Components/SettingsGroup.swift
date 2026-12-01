import AppKit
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
                .modifier(RevealTransition())
            }
        }
        .clipped()
    }
}

/// How a group's card appears: sliding out from under its header, or just
/// fading with Reduce Motion on. A modifier, so it can read the environment.
struct RevealTransition: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content.transition(
            reduceMotion
                ? AnyTransition(OpacityTransition())
                : AnyTransition(MoveTransition(edge: .top).combined(with: OpacityTransition()))
        )
    }
}

/// A group title with its icon, a rule and a chevron, all one button that
/// toggles the group — a single control for the keyboard and VoiceOver. An
/// accessory (such as a desktop's name field) sits beside it and stays editable.
struct SettingsGroupHeader<Accessory: View>: View {
    let title: String
    let icon: SettingIcon
    @Binding var isExpanded: Bool
    @ViewBuilder let accessory: Accessory

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 8) {
            Button(action: toggle) {
                Label(title, icon: icon)
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.primary)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(title)
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
            accessory
            Button(action: toggle) {
                HStack(spacing: 8) {
                    HeaderRule()
                    DisclosureChevron(isExpanded: isExpanded)
                }
                .frame(minHeight: 24)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // The title button already speaks for the group.
            .accessibilityHidden(true)
        }
        .padding(.horizontal, 4)
    }

    private func toggle() {
        withAnimation(reduceMotion ? nil : .smooth(duration: 0.3)) { isExpanded.toggle() }
    }
}

/// The chevron at the right end of a collapsible header: points right when
/// closed, down when open.
struct DisclosureChevron: View {
    let isExpanded: Bool

    var body: some View {
        Image(systemName: "chevron.right")
            .font(.callout.weight(.semibold))
            .foregroundStyle(.secondary)
            .rotationEffect(.degrees(isExpanded ? 90 : 0))
            .frame(width: 20, height: 20)
    }
}

/// The hairline running from a header's title to its chevron, tying the two together.
struct HeaderRule: View {
    var body: some View {
        Rectangle()
            .fill(Color(nsColor: .separatorColor))
            .frame(maxWidth: .infinity)
            .frame(height: 1)
            .padding(.horizontal, 4)
    }
}

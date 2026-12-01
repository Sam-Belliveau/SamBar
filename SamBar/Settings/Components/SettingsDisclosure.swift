import SwiftUI

/// A row that expands to show nested rows; clicking anywhere on its title
/// toggles it, and the nested rows slide in beneath.
struct SettingsDisclosure<Label: View, Content: View>: View {
    private let label: Label
    private let content: Content
    @State private var isExpanded: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        startsExpanded: Bool = true,
        @ViewBuilder label: () -> Label,
        @ViewBuilder content: () -> Content
    ) {
        self.label = label()
        self.content = content()
        _isExpanded = State(initialValue: startsExpanded)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: toggle) {
                HStack {
                    label
                    HeaderRule()
                    DisclosureChevron(isExpanded: isExpanded)
                }
                .foregroundStyle(.primary)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
            .zIndex(1)
            if isExpanded {
                VStack(alignment: .leading, spacing: 8) { content }
                    .padding(.leading, 30)
                    .modifier(RevealTransition())
            }
        }
        .clipped()
        .containerValue(\.drawsOwnDivider, true)
    }

    private func toggle() {
        withAnimation(reduceMotion ? nil : .smooth(duration: 0.3)) { isExpanded.toggle() }
    }
}

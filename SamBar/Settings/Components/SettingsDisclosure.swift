import SwiftUI

/// A row that expands to show nested rows; clicking anywhere on its title
/// toggles it, and the nested rows slide in beneath.
struct SettingsDisclosure<Label: View, Content: View>: View {
    @ViewBuilder let label: Label
    @ViewBuilder let content: Content
    @State private var isExpanded = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: toggle) {
                HStack {
                    label
                    Spacer(minLength: 0)
                    DisclosureChevron(isExpanded: isExpanded, toggle: toggle)
                }
                .foregroundStyle(.primary)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            .zIndex(1)
            if isExpanded {
                VStack(alignment: .leading, spacing: 8) { content }
                    .padding(.leading, 30)
                    .transition(AnyTransition(MoveTransition(edge: .top).combined(with: OpacityTransition())))
            }
        }
        .clipped()
    }

    private func toggle() {
        withAnimation(.smooth(duration: 0.3)) { isExpanded.toggle() }
    }
}

import SwiftUI

/// A row that expands to show nested rows; clicking anywhere on its title
/// toggles it, and the nested rows slide in beneath.
struct SettingsDisclosure<Label: View, Content: View>: View {
    @ViewBuilder let label: Label
    @ViewBuilder let content: Content
    @State private var isExpanded = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
    }

    private func toggle() {
        withAnimation(reduceMotion ? nil : .smooth(duration: 0.3)) { isExpanded.toggle() }
    }
}

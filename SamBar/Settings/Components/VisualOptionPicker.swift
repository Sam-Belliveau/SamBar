import SwiftUI

/// Picks one option by clicking a rendered preview of it, for choices that are
/// easier seen than described (placement, material).
struct VisualOptionPicker<Option: Hashable & Identifiable, Preview: View>: View {
    let title: String
    let systemImage: String
    @Binding var selection: Option
    let options: [Option]
    let name: (Option) -> String
    @ViewBuilder let preview: (Option) -> Preview

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: systemImage)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 260), spacing: 12)], spacing: 12) {
                ForEach(options) { option in
                    tile(option)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func tile(_ option: Option) -> some View {
        let isSelected = option == selection
        let outline = RoundedRectangle(cornerRadius: 9, style: .continuous)
        return Button {
            selection = option
        } label: {
            VStack(spacing: 6) {
                preview(option)
                    .frame(maxWidth: .infinity)
                    .frame(height: 80)
                    .clipShape(outline)
                    .overlay {
                        outline.strokeBorder(
                            isSelected ? Color.accentColor : Color.secondary.opacity(0.25),
                            lineWidth: isSelected ? 2.5 : 1
                        )
                    }
                Text(name(option))
                    .font(.callout)
                    .foregroundStyle(isSelected ? .primary : .secondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

import SwiftUI

/// A settings section whose header collapses it. Groups start expanded (except
/// Advanced ones) and reset whenever the page is shown again.
struct SettingsGroup<Content: View>: View {
    private let title: String
    private let systemImage: String
    private let footer: String?
    private let content: Content
    @State private var isExpanded: Bool

    init(
        _ title: String,
        systemImage: String,
        footer: String? = nil,
        startsExpanded: Bool = true,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.systemImage = systemImage
        self.footer = footer
        self.content = content()
        _isExpanded = State(initialValue: startsExpanded)
    }

    var body: some View {
        Section {
            if isExpanded { content }
        } header: {
            SettingsGroupHeader(title: title, systemImage: systemImage, isExpanded: $isExpanded)
        } footer: {
            if isExpanded, let footer {
                Text(footer)
            }
        }
    }
}

/// A group title with its icon and a disclosure chevron; the whole row toggles.
struct SettingsGroupHeader<Accessory: View>: View {
    let title: String
    let systemImage: String
    @Binding var isExpanded: Bool
    private let accessory: Accessory

    init(
        title: String,
        systemImage: String,
        isExpanded: Binding<Bool>,
        @ViewBuilder accessory: () -> Accessory = { EmptyView() }
    ) {
        self.title = title
        self.systemImage = systemImage
        _isExpanded = isExpanded
        self.accessory = accessory()
    }

    var body: some View {
        HStack(spacing: 8) {
            Button {
                withAnimation(.snappy(duration: 0.25)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        .frame(width: 10)
                    Label(title, systemImage: systemImage)
                        .font(.headline)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .focusEffectDisabled()
            accessory
            Spacer(minLength: 0)
        }
    }
}

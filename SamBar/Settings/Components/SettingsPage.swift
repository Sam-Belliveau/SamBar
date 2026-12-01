import AppKit
import SwiftUI

/// A settings page: a scrolling column of groups, with the row styles that give
/// every control the same label-left, control-right layout.
///
/// Pages are laid out by hand rather than with `Form`, whose table-backed rows
/// can't slide a group open and re-render slowly with many rows.
struct SettingsPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                content
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
            .frame(maxWidth: 700)
            .frame(maxWidth: .infinity)
        }
        .toggleStyle(SettingsToggleStyle())
        .labeledContentStyle(SettingsRowStyle())
        .labelStyle(SettingsLabelStyle())
    }
}

/// The rounded card holding a group's rows, with dividers between them.
struct SettingsCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    if index > 0 && !row.containerValues.drawsOwnDivider {
                        Divider().padding(.leading, 12)
                            .accessibilityHidden(true)
                    }
                    row
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .frame(minHeight: 34)
                }
            }
        }
        .background(Color(nsColor: .quaternarySystemFill), in: .rect(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10).strokeBorder(Color(nsColor: .separatorColor), lineWidth: 0.5)
        }
    }
}

extension ContainerValues {
    /// The row starts with a rule of its own, such as a disclosure's header,
    /// so the card doesn't draw a divider above it.
    @Entry var drawsOwnDivider = false
}

/// Label (with optional subtitle) on the left, control on the right.
struct SettingsRowStyle: LabeledContentStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .center, spacing: 12) {
            SettingsRowLabel { configuration.label }
            Spacer(minLength: 12)
            configuration.content
        }
    }
}

/// A toggle as a row: its label on the left, a switch on the right.
struct SettingsToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .center, spacing: 12) {
            SettingsRowLabel { configuration.label }
            Spacer(minLength: 12)
            Toggle(isOn: configuration.$isOn) { configuration.label }
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.mini)
        }
    }
}

/// A row's label: the first view is the title, any further text is a subtitle.
struct SettingsRowLabel<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Group(subviews: content) { parts in
                ForEach(Array(parts.enumerated()), id: \.element.id) { index, part in
                    if index == 0 {
                        part
                    } else {
                        part
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .padding(.leading, SettingsLabelStyle.iconWidth + SettingsLabelStyle.gap)
                    }
                }
            }
        }
    }
}

/// Icons in one fixed-width column, so every title in the menu starts at the same x.
struct SettingsLabelStyle: LabelStyle {
    static let iconWidth: CGFloat = 22
    static let gap: CGFloat = 8

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Self.gap) {
            configuration.icon
                .frame(width: Self.iconWidth, alignment: .center)
            configuration.title
        }
    }
}

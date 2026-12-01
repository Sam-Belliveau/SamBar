import SwiftUI

/// An option with a user-facing name, which `SettingsPicker` can list.
protocol SettingOption: CaseIterable, Identifiable, Hashable where AllCases: RandomAccessCollection {
    var title: String { get }
}

extension FontWeight: SettingOption {}
extension PillPlacement: SettingOption {}
extension PillMaterial: SettingOption {}
extension BarAppearance: SettingOption {}
extension AppIconStyle: SettingOption {}
extension AppIconOrder: SettingOption {}
extension DesktopLabelStyle: SettingOption {}
extension MarqueeMode: SettingOption {}
extension EventTimeStyle: SettingOption {}
extension CalendarClickAction: SettingOption {}
extension AssignmentSyncMode: SettingOption {}

/// A row with a pop-up menu of every case of an option.
struct SettingsPicker<Option: SettingOption>: View {
    let title: String
    let icon: SettingIcon
    @Binding var selection: Option

    var body: some View {
        LabeledContent {
            Picker(title, selection: $selection) {
                ForEach(Option.allCases) { Text($0.title).tag($0) }
            }
            .labelsHidden()
            .fixedSize()
        } label: {
            Label(title, icon: icon)
        }
    }
}

/// A row with a color well for a persisted hex color.
struct SettingsColorRow: View {
    let title: String
    let icon: SettingIcon
    @Binding var hex: String

    var body: some View {
        LabeledContent {
            ColorPicker(title, selection: $hex.asColor).labelsHidden()
        } label: {
            Label(title, icon: icon)
        }
    }
}

/// A row with −/+ buttons for a whole number; the title shows the value.
struct SettingsCounter: View {
    let title: String
    let icon: SettingIcon
    @Binding var value: Int
    let range: ClosedRange<Int>
    var step = 1

    var body: some View {
        LabeledContent {
            PlusMinusButtons(value: $value, range: range, step: step)
        } label: {
            Label(title, icon: icon)
        }
    }
}

/// Joined − and + buttons, each disabled at its end of the range.
struct PlusMinusButtons: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    var step = 1

    var body: some View {
        ControlGroup {
            Button("Fewer", systemImage: "minus") { value = max(range.lowerBound, value - step) }
                .disabled(value <= range.lowerBound)
            Button("More", systemImage: "plus") { value = min(range.upperBound, value + step) }
                .disabled(value >= range.upperBound)
        }
        .labelStyle(.iconOnly)
        .fixedSize()
    }
}

/// A row with a text field on the right.
struct SettingsTextRow: View {
    let title: String
    let icon: SettingIcon
    let prompt: String
    @Binding var text: String

    var body: some View {
        LabeledContent {
            TextField(title, text: $text, prompt: Text(prompt))
                .labelsHidden()
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 300)
        } label: {
            Label(title, icon: icon)
        }
    }
}

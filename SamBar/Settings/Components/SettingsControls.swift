import SwiftUI

/// An option with a user-facing name, which `SettingsPicker` can list.
protocol SettingOption: CaseIterable, Identifiable, Hashable where AllCases: RandomAccessCollection {
    var title: String { get }
}

extension FontWeight: SettingOption {}
extension PillPlacement: SettingOption {}
extension PillMaterial: SettingOption {}
extension GlassFrost: SettingOption {}
extension AppIconStyle: SettingOption {}
extension AppIconOrder: SettingOption {}
extension DesktopLabelStyle: SettingOption {}
extension MarqueeMode: SettingOption {}
extension EventTimeStyle: SettingOption {}
extension CalendarClickAction: SettingOption {}
extension AssignmentSyncMode: SettingOption {}
extension ClockFormat: SettingOption {}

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

/// A row with a number field and a stepper, for counts that may change by a lot.
struct SettingsNumberRow: View {
    let title: String
    let icon: SettingIcon
    @Binding var value: Int
    let range: ClosedRange<Int>
    let unit: String

    var body: some View {
        LabeledContent {
            HStack(spacing: 6) {
                TextField(title, value: clamped, format: .number)
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 48)
                Stepper(title, value: clamped, in: range)
                    .labelsHidden()
                Text(unit).foregroundStyle(.secondary)
            }
        } label: {
            Label(title, icon: icon)
        }
    }

    private var clamped: Binding<Int> {
        Binding(get: { value }, set: { value = $0.clamped(to: range) })
    }
}

/// A row choosing a duration in minutes from common presets, with Off for 0.
struct SettingsMinutesPicker: View {
    let title: String
    let icon: SettingIcon
    @Binding var minutes: Int
    var presets = [0, 15, 30, 60, 120, 240, 480, 720]

    var body: some View {
        LabeledContent {
            Picker(title, selection: $minutes) {
                ForEach(options, id: \.self) { Text(Self.describe($0)).tag($0) }
            }
            .labelsHidden()
            .fixedSize()
        } label: {
            Label(title, icon: icon)
        }
    }

    /// The presets, plus the current value if it isn't one of them.
    private var options: [Int] {
        presets.contains(minutes) ? presets : (presets + [minutes]).sorted()
    }

    static func describe(_ minutes: Int) -> String {
        guard minutes > 0 else { return "Off" }
        let duration = Duration.seconds(minutes * 60)
        return duration.formatted(.units(allowed: [.hours, .minutes], width: .wide))
    }
}

/// Joined − and + buttons, each disabled at its end of the range.
struct PlusMinusButtons: View {
    let title: String
    @Binding var value: Int
    let range: ClosedRange<Int>
    var step = 1

    var body: some View {
        ControlGroup {
            Button("Decrease \(title)", systemImage: "minus") { value = max(range.lowerBound, value - step) }
                .disabled(value <= range.lowerBound)
            Button("Increase \(title)", systemImage: "plus") { value = min(range.upperBound, value + step) }
                .disabled(value >= range.upperBound)
        }
        .labelStyle(.iconOnly)
        .fixedSize()
    }
}

/// A row with a button that resets settings, after asking, since it can't be undone.
struct RestoreDefaultsRow: View {
    let title: String
    let restore: @MainActor () -> Void
    @State private var isConfirming = false

    var body: some View {
        LabeledContent {
            Button("Restore Defaults…") { isConfirming = true }
                .confirmationDialog("Restore default \(title)?", isPresented: $isConfirming) {
                    Button("Restore Defaults", role: .destructive, action: restore)
                } message: {
                    Text("This can’t be undone.")
                }
        } label: {
            Label("Restore default \(title)", systemImage: "arrow.counterclockwise")
        }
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

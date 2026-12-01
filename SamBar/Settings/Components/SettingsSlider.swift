import SwiftUI

/// A labelled slider that shows its value, for every numeric setting.
struct SettingsSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step = 1.0
    var unit = "pt"

    var body: some View {
        LabeledContent(title) {
            HStack {
                Slider(value: $value, in: range, step: step)
                Text(formatted)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 64, alignment: .trailing)
            }
        }
    }

    private var formatted: String {
        let number = step < 1 ? value.formatted(.number.precision(.fractionLength(1...2))) : String(Int(value))
        return unit.isEmpty ? number : "\(number) \(unit)"
    }
}

extension Binding where Value == Double {
    /// Shows a 0…1 fraction as 0…100 on a slider.
    var asPercent: Binding<Double> {
        Binding<Double>(get: { wrappedValue * 100 }, set: { wrappedValue = $0 / 100 })
    }
}

extension Binding where Value == Int {
    /// Lets integer settings use `SettingsSlider`.
    var asDouble: Binding<Double> {
        Binding<Double>(get: { Double(wrappedValue) }, set: { wrappedValue = Int($0.rounded()) })
    }
}

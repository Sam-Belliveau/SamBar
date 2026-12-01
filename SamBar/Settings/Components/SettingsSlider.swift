import SwiftUI

/// How a slider's value is written next to it.
enum SliderUnit {
    case points
    case percent
    case seconds
    case pointsPerSecond

    func format(_ value: Double) -> String {
        switch self {
        case .points: "\(Int(value.rounded())) pt"
        case .percent: "\(Int((value * 100).rounded()))%"
        case .seconds: value.formatted(.number.precision(.fractionLength(2))) + " s"
        case .pointsPerSecond: "\(Int(value.rounded())) pt/s"
        }
    }
}

/// A labelled, continuous slider that shows its value. Values snap to `step`
/// through the binding, so the track has no tick marks.
struct SettingsSlider: View {
    let title: String
    let icon: SettingIcon
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step = 1.0
    var unit = SliderUnit.points

    var body: some View {
        LabeledContent {
            HStack(spacing: 12) {
                Slider(value: snapped, in: range)
                Text(unit.format(value))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 56, alignment: .trailing)
            }
            .frame(maxWidth: 300)
        } label: {
            Label(title, icon: icon)
        }
    }

    private var snapped: Binding<Double> {
        Binding(
            get: { value },
            set: { value = (($0 / step).rounded() * step).clamped(to: range) }
        )
    }
}

extension Binding where Value == Int {
    /// Lets integer settings use `SettingsSlider`.
    var asDouble: Binding<Double> {
        Binding<Double>(get: { Double(wrappedValue) }, set: { wrappedValue = Int($0.rounded()) })
    }
}

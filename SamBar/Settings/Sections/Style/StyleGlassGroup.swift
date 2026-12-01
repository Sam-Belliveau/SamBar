import SwiftUI

/// Every setting AppKit's Liquid Glass has, for experimenting: the glass view's
/// private properties and each numeric input of its filters, as read from the
/// bar's own glass. Anything left alone keeps AppKit's value.
struct StyleGlassGroup: View {
    @Environment(StyleSettings.self) private var style
    @State private var layer = GlassLayerKind.base

    private let catalog = GlassCatalog.shared

    var body: some View {
        SettingsGroup(
            "Glass Parameters",
            systemImage: "drop",
            footer: "AppKit's private Liquid Glass settings, read from the bar's own glass. "
                + "Changes show at once; ↺ returns a value to AppKit's own.",
            startsExpanded: false
        ) {
            Picker("Glass", selection: $layer) {
                ForEach(GlassLayerKind.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            if layer == .edge {
                GlassValueRow(
                    title: "Opacity over Liquid Glass",
                    defaultValue: LayeredGlass.defaultEdgeOpacity,
                    range: 0...1,
                    value: edgeOpacity
                )
            }
            SettingsColorRow(title: "Tint", icon: "paintpalette", hex: tint)
            let inputs = catalog.inputs[layer] ?? []
            if inputs.isEmpty {
                Text("These appear once the bar has drawn this glass.")
                    .foregroundStyle(.secondary)
            } else {
                properties
                ForEach(filters(inputs), id: \.self) { filter in
                    SettingsDisclosure(startsExpanded: false) {
                        Label(GlassNames.title(filter), systemImage: "camera.filters")
                    } content: {
                        ForEach(inputs.filter { $0.filter == filter }) { input in
                            GlassValueRow(
                                title: GlassNames.title(input.input),
                                defaultValue: input.defaultValue,
                                range: GlassValueRange.range(for: input.input, around: input.defaultValue),
                                value: override(input.id)
                            )
                        }
                    }
                }
            }
            LabeledContent {
                Button("Reset") { reset() }
                    .disabled(style.glassTuning.isEmpty)
            } label: {
                Label("Use AppKit's values for everything", systemImage: "arrow.counterclockwise")
            }
        }
    }

    @ViewBuilder private var properties: some View {
        let defaults = catalog.properties[layer] ?? [:]
        let available = GlassViewProperty.all.filter { defaults[$0.key] != nil }
        if !available.isEmpty {
            SettingsDisclosure(startsExpanded: false) {
                Label("Glass View", systemImage: "rectangle.on.rectangle")
            } content: {
                ForEach(available) { property in
                    GlassValueRow(
                        title: property.title,
                        defaultValue: defaults[property.key] ?? 0,
                        range: property.kind == .flag ? 0...1 : 0...8,
                        step: 1,
                        value: override(GlassTuning.propertyKey(property))
                    )
                }
            }
        }
    }

    /// Filter names, in the order the glass applies them.
    private func filters(_ inputs: [GlassCatalog.Input]) -> [String] {
        var seen = Set<String>()
        return inputs.map(\.filter).filter { seen.insert($0).inserted }
    }

    private func override(_ key: String) -> Binding<Double?> {
        let layer = layer
        return Binding(
            get: { style.glassTuning[layer, key] },
            set: { value in
                var tuning = style.glassTuning
                tuning[layer, key] = value
                style.glassTuning = tuning
            }
        )
    }

    private var edgeOpacity: Binding<Double?> {
        Binding(
            get: { style.glassTuning.edgeOpacity },
            set: { value in
                var tuning = style.glassTuning
                tuning.edgeOpacity = value
                style.glassTuning = tuning
            }
        )
    }

    /// No tint is stored as fully transparent.
    private var tint: Binding<String> {
        let layer = layer
        return Binding(
            get: { style.glassTuning.tint(for: layer) ?? "#00000000" },
            set: { hex in
                var tuning = style.glassTuning
                tuning.setTint(HexColor.nsColor(hex).alphaComponent > 0.001 ? hex : nil, for: layer)
                style.glassTuning = tuning
            }
        )
    }

    private func reset() {
        style.glassTuning = GlassTuning()
    }
}

/// One glass value: a slider over a range that suits it, a field for any exact
/// value, and a button back to AppKit's own value once it has been changed.
private struct GlassValueRow: View {
    let title: String
    let defaultValue: Double
    let range: ClosedRange<Double>
    var step: Double?
    @Binding var value: Double?

    var body: some View {
        LabeledContent {
            HStack(spacing: 8) {
                Slider(value: current, in: sliderRange) { Text(title) }
                    .labelsHidden()
                TextField(title, value: current, format: .number.precision(.fractionLength(0...3)))
                    .labelsHidden()
                    .multilineTextAlignment(.trailing)
                    .frame(width: 64)
                Button {
                    value = nil
                } label: {
                    Image(systemName: "arrow.uturn.backward")
                }
                .buttonStyle(.borderless)
                .help("Use AppKit's value, \(defaultValue.formatted(.number.precision(.fractionLength(0...3))))")
                .accessibilityLabel("Use AppKit's value")
                .opacity(value == nil ? 0 : 1)
                .disabled(value == nil)
            }
            .frame(maxWidth: 300)
        } label: {
            Text(title)
                .fontWeight(value == nil ? .regular : .semibold)
        }
    }

    /// Wide enough for AppKit's value and any value typed into the field.
    private var sliderRange: ClosedRange<Double> {
        let shown = value ?? defaultValue
        return min(range.lowerBound, shown)...max(range.upperBound, shown)
    }

    private var current: Binding<Double> {
        Binding(
            get: { value ?? defaultValue },
            set: { newValue in
                let snapped = step.map { (newValue / $0).rounded() * $0 } ?? newValue
                value = abs(snapped - defaultValue) < 0.0001 ? nil : snapped
            }
        )
    }
}

/// A sensible slider range for a glass input, judged from its name and
/// AppKit's value; any other value can still be typed in.
enum GlassValueRange {
    static func range(for input: String, around value: Double) -> ClosedRange<Double> {
        let magnitude = abs(value)
        if input.contains("Opacity") || input.contains("Enabled") || input.hasSuffix("Mask") {
            return 0...1
        }
        if input.contains("Angle") || input.contains("Spread") {
            return 0...(2 * Double.pi)
        }
        if ["Saturation", "White", "Black", "Luma", "Headroom", "Clamp", "Blend", "Contribution"]
            .contains(where: input.contains) {
            return 0...max(3, magnitude * 2)
        }
        if input.contains("Bias") {
            return -1...1
        }
        if input.contains("Radius") || input.contains("Width") {
            return 0...max(40, magnitude * 4)
        }
        let limit = max(60, magnitude * 4)
        return -limit...limit
    }
}

import AppKit
import QuartzCore

/// Tunes one `NSGlassEffectView` past what AppKit exposes.
///
/// AppKit draws glass through private Core Animation filters (a backdrop layer's
/// `glassBackground`, and others) whose inputs are tuned for large surfaces.
/// This sets any of their numeric inputs, and the view's private properties, to
/// values from `GlassTuning`; anything not set keeps AppKit's value, except the
/// inner refraction, which `refraction` and `reach` scale.
///
/// Everything is private, so it is looked up by name and left alone if it isn't
/// there. macOS rebuilds the filters when the glass updates, so the values are
/// re-applied whenever the layers lay out or the filters change.
@MainActor
final class GlassTuner {
    private static let refractionAmount = "glassBackground.inputInnerRefractionAmount"
    private static let refractionHeight = "glassBackground.inputInnerRefractionHeight"

    let kind: GlassLayerKind
    private weak var view: NSView?
    private var refraction = 1.0
    private var reach = 1.0
    private var overrides: [String: Double] = [:]

    /// AppKit's values, read before the first change: per layer, then per `"filter.input"`.
    private var originals: [ObjectIdentifier: [String: Double]] = [:]
    private var propertyOriginals: [String: Double] = [:]
    private var observations: [ObjectIdentifier: NSKeyValueObservation] = [:]

    init(kind: GlassLayerKind, view: NSView) {
        self.kind = kind
        self.view = view
    }

    func configure(refraction: Double, reach: Double, overrides: [String: Double]) {
        guard refraction != self.refraction || reach != self.reach || overrides != self.overrides else { return }
        self.refraction = refraction
        self.reach = reach
        self.overrides = overrides
        apply()
    }

    func apply() {
        guard let view, let root = view.layer else { return }
        CATransaction.begin()
        // No implicit animation: the glass would visibly ease between values.
        CATransaction.setDisableActions(true)
        applyProperties(to: view)
        var found: [GlassCatalog.Input] = []
        visit(root, found: &found)
        CATransaction.commit()
        GlassCatalog.shared.record(found, properties: propertyOriginals, for: kind)
    }

    private func applyProperties(to view: NSView) {
        for property in GlassViewProperty.all where view.responds(to: NSSelectorFromString("set\(property.key):")) {
            guard let current = (view.value(forKey: property.key) as? NSNumber)?.doubleValue else { continue }
            let original = propertyOriginals[property.key] ?? current
            propertyOriginals[property.key] = original
            let target = overrides[GlassTuning.propertyKey(property)] ?? original
            guard current != target else { continue }
            let value = switch property.kind {
            case .flag: NSNumber(value: target != 0)
            case .level: NSNumber(value: Int(target.rounded()))
            }
            view.setValue(value, forKey: property.key)
        }
    }

    private func visit(_ layer: CALayer, found: inout [GlassCatalog.Input]) {
        if let filters = layer.filters as? [NSObject], !filters.isEmpty {
            tune(layer, filters: filters, found: &found)
        }
        for sublayer in layer.sublayers ?? [] {
            visit(sublayer, found: &found)
        }
    }

    private func tune(_ layer: CALayer, filters: [NSObject], found: inout [GlassCatalog.Input]) {
        let id = ObjectIdentifier(layer)
        var layerOriginals = originals[id] ?? [:]
        for filter in filters {
            guard let name = filter.value(forKey: "name") as? String,
                  filter.responds(to: NSSelectorFromString("inputKeys")),
                  let inputs = filter.value(forKey: "inputKeys") as? [String]
            else { continue }
            for input in inputs {
                // Only numbers: colors, sizes and images are left alone.
                guard let current = (filter.value(forKey: input) as? NSNumber)?.doubleValue else { continue }
                let key = "\(name).\(input)"
                let original = layerOriginals[key] ?? current
                layerOriginals[key] = original
                found.append(GlassCatalog.Input(filter: name, input: input, defaultValue: original))
                let target = overrides[key] ?? scaled(original, key: key)
                // A filter on a layer only changes through the layer's key path.
                if abs(current - target) > 0.0001 {
                    layer.setValue(target, forKeyPath: "filters.\(name).\(input)")
                }
            }
        }
        originals[id] = layerOriginals
        observeResets(of: layer, id: id)
    }

    private func scaled(_ value: Double, key: String) -> Double {
        switch key {
        case Self.refractionAmount: value * refraction
        case Self.refractionHeight: value * reach
        default: value
        }
    }

    private func observeResets(of layer: CALayer, id: ObjectIdentifier) {
        guard observations[id] == nil else { return }
        observations[id] = layer.observe(\.filters) { [weak self] _, _ in
            Task { @MainActor in self?.apply() }
        }
    }
}

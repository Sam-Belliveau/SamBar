import AppKit
import QuartzCore

/// Tunes one `NSGlassEffectView` past what AppKit exposes.
///
/// AppKit draws glass through private Core Animation filters (a backdrop layer's
/// `glassBackground`, and others) whose inputs are tuned for large surfaces.
/// This sets any of their numeric inputs to
/// values from `GlassTuning` (a `GlassFrost` preset); anything not set keeps
/// AppKit's value, except the inner refraction, which `refraction` and `reach` scale.
///
/// Everything is private, so it is looked up by name and left alone if it isn't
/// there. macOS rebuilds the filters when the glass updates, so the values are
/// re-applied whenever the layers lay out or the filters change.
@MainActor
final class GlassTuner {
    private static let refractionAmount = "glassBackground.inputInnerRefractionAmount"
    private static let refractionHeight = "glassBackground.inputInnerRefractionHeight"
    private static let blurRadius = "glassBackground.inputBlurRadius"
    private static let marginKey = "marginWidth"

    let kind: GlassLayerKind
    private weak var view: NSView?
    private var refraction = 1.0
    private var reach = 1.0
    private var overrides: [String: Double] = [:]

    /// AppKit's values, read before the first change: per layer, then per `"filter.input"`.
    private var originals: [ObjectIdentifier: [String: Double]] = [:]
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
        visit(root)
        CATransaction.commit()
    }

    private func visit(_ layer: CALayer) {
        if let filters = layer.filters as? [NSObject], !filters.isEmpty {
            tune(layer, filters: filters)
        }
        for sublayer in layer.sublayers ?? [] {
            visit(sublayer)
        }
    }

    private func tune(_ layer: CALayer, filters: [NSObject]) {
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
                let target = overrides[key] ?? scaled(original, key: key)
                // A filter on a layer only changes through the layer's key path.
                if abs(current - target) > 0.0001 {
                    layer.setValue(target, forKeyPath: "filters.\(name).\(input)")
                }
            }
        }
        widenCapture(of: layer, originals: &layerOriginals)
        originals[id] = layerOriginals
        observeResets(of: layer, id: id)
    }

    /// A backdrop layer captures only what is under it, plus a point or so.
    /// Blur and refraction near the edge reach past that, into nothing, which
    /// darkens the rim while the middle shows the true color. So the capture
    /// reaches as far as the blur and the refraction do.
    private func widenCapture(of layer: CALayer, originals: inout [String: Double]) {
        guard let blur = originals[Self.blurRadius],
              layer.responds(to: NSSelectorFromString("setMarginWidth:")),
              let current = (layer.value(forKey: Self.marginKey) as? NSNumber)?.doubleValue
        else { return }
        let original = originals[Self.marginKey] ?? current
        originals[Self.marginKey] = original
        let reachOfBlur = (overrides[Self.blurRadius] ?? blur) * 2
        let reachOfRefraction = abs(overrides[Self.refractionAmount] ?? scaled(
            originals[Self.refractionAmount] ?? 0,
            key: Self.refractionAmount
        ))
        let target = max(original, (max(reachOfBlur, reachOfRefraction)).rounded(.up))
        if current != target {
            layer.setValue(target, forKey: Self.marginKey)
        }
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

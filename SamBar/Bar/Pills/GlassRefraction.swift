import AppKit
import QuartzCore

/// Scales how strongly Liquid Glass bends what is behind it.
///
/// AppKit draws glass through a `glassBackground` filter on a backdrop layer,
/// whose inner-refraction inputs are tuned for large surfaces: on a pill a
/// couple of dozen points tall they barely bend anything. This multiplies the
/// refraction amount (and, more gently, the band it spans) by `factor`.
///
/// The filter is private, so everything is looked up by name and left alone if
/// it isn't there. macOS rebuilds the filter when the glass updates, so the
/// values are re-applied whenever the layers lay out or the filters change.
@MainActor
final class GlassRefraction {
    private static let filterName = "glassBackground"
    private static let amountKey = "inputInnerRefractionAmount"
    private static let heightKey = "inputInnerRefractionHeight"

    var factor = 1.0 {
        didSet { if factor != oldValue { apply() } }
    }

    private weak var root: CALayer?
    /// Each backdrop layer's own values, read before the first change.
    private var originals: [ObjectIdentifier: (amount: Double, height: Double)] = [:]
    private var observations: [ObjectIdentifier: NSKeyValueObservation] = [:]

    func attach(to root: CALayer?) {
        self.root = root
        apply()
    }

    func apply() {
        guard let root else { return }
        CATransaction.begin()
        // No implicit animation: the glass would visibly ease between strengths.
        CATransaction.setDisableActions(true)
        visit(root)
        CATransaction.commit()
    }

    private func visit(_ layer: CALayer) {
        if NSStringFromClass(type(of: layer)) == "CABackdropLayer" {
            tune(layer)
        }
        for sublayer in layer.sublayers ?? [] {
            visit(sublayer)
        }
    }

    private func tune(_ layer: CALayer) {
        guard let filter = (layer.filters as? [NSObject])?.first(where: {
            $0.value(forKey: "name") as? String == Self.filterName
        }) else { return }
        let id = ObjectIdentifier(layer)
        let base = originals[id] ?? {
            let read = (
                amount: (filter.value(forKey: Self.amountKey) as? Double) ?? 0,
                height: (filter.value(forKey: Self.heightKey) as? Double) ?? 0
            )
            originals[id] = read
            return read
        }()
        set(base.amount * factor, Self.amountKey, on: layer, current: filter)
        set(base.height * min(max(factor.squareRoot(), 1), 2), Self.heightKey, on: layer, current: filter)
        observeResets(of: layer, id: id)
    }

    /// A filter on a layer only changes through the layer's key path.
    private func set(_ value: Double, _ key: String, on layer: CALayer, current filter: NSObject) {
        guard let now = filter.value(forKey: key) as? Double, abs(now - value) > 0.001 else { return }
        layer.setValue(value, forKeyPath: "filters.\(Self.filterName).\(key)")
    }

    private func observeResets(of layer: CALayer, id: ObjectIdentifier) {
        guard observations[id] == nil else { return }
        observations[id] = layer.observe(\.filters) { [weak self] _, _ in
            Task { @MainActor in self?.apply() }
        }
    }
}

import AppKit
import SwiftUI

/// Liquid Glass for a pill, built from AppKit's `NSGlassEffectView` the way
/// macOS draws small glass controls (and as jbroma/liquid-bar does): regular
/// glass, with a layer of the variant that carries a fine bright edge on top.
///
/// The variant and the shared backdrop group are private settings, so they are
/// used only when the glass view answers to them; otherwise this falls back to
/// plain public glass of the nearest style.
struct LayeredGlass: NSViewRepresentable {
    enum Kind: Equatable {
        /// Regular glass with the bright-edged variant over it.
        case regular
        /// The bright-edged clear variant alone.
        case clear
    }

    let kind: Kind
    let cornerRadius: CGFloat
    var options = GlassOptions()
    /// Settings previews draw their own backdrop inside the window, so their
    /// glass must sample the window's content rather than what is behind it.
    var samplesWindowContent = false

    /// Private glass variant 19: clear glass with a fine bright edge.
    private static let brightEdgeVariant = 19
    /// How strongly the bright edge shows over regular glass, unless tuned.
    static let defaultEdgeOpacity = 0.6

    private static let hasPrivateSetters: Bool = {
        let probe = NSGlassEffectView()
        return ["set_variant:", "set_backdropGroupName:"].allSatisfy { probe.responds(to: Selector($0)) }
    }()

    private struct Layer {
        let style: NSGlassEffectView.Style?
        let variant: Int?
        let kind: GlassLayerKind
        /// Laid over another layer, at the edge opacity.
        let isOverlay: Bool
    }

    func makeNSView(context: Context) -> NSView {
        let stack = GlassStack()
        for layer in layers {
            let glass = NSGlassEffectView()
            glass.cornerRadius = cornerRadius
            if let style = layer.style { glass.style = style }
            if let variant = layer.variant { glass.setValue(variant, forKey: "_variant") }
            stack.add(glass, kind: layer.kind, isOverlay: layer.isOverlay)
        }
        // In one backdrop group every layer samples what is behind the window,
        // not the glass layer beneath it.
        if Self.hasPrivateSetters && !samplesWindowContent {
            let group = UUID().uuidString
            for glass in stack.subviews { glass.setValue(group, forKey: "_backdropGroupName") }
        }
        stack.configure(options)
        return stack
    }

    func updateNSView(_ view: NSView, context: Context) {
        for case let glass as NSGlassEffectView in view.subviews where glass.cornerRadius != cornerRadius {
            glass.cornerRadius = cornerRadius
        }
        (view as? GlassStack)?.configure(options)
    }

    private var layers: [Layer] {
        guard Self.hasPrivateSetters else {
            return kind == .clear
                ? [Layer(style: .clear, variant: nil, kind: .edge, isOverlay: false)]
                : [Layer(style: .regular, variant: nil, kind: .base, isOverlay: false)]
        }
        let edge = Layer(style: nil, variant: Self.brightEdgeVariant, kind: .edge, isOverlay: kind == .regular)
        switch kind {
        case .regular: return [Layer(style: nil, variant: nil, kind: .base, isOverlay: false), edge]
        case .clear: return [edge]
        }
    }
}

/// How glass bends and looks beyond AppKit's defaults; see `GlassTuner`.
struct GlassOptions: Equatable, Sendable {
    /// Strength of the inner refraction; 1 is AppKit's own.
    var refraction = 1.0
    /// How far in from the edge the refraction reaches; 1 is AppKit's own.
    var reach = 1.0
    var tuning = GlassTuning()
}

/// Glass layers stacked on top of one another, each filling the stack, tuned
/// once AppKit has built the glass's layers.
private final class GlassStack: NSView {
    private var tuners: [GlassTuner] = []
    private var overlays: [NSView] = []

    func add(_ glass: NSGlassEffectView, kind: GlassLayerKind, isOverlay: Bool) {
        addSubview(glass)
        tuners.append(GlassTuner(kind: kind, view: glass))
        if isOverlay { overlays.append(glass) }
    }

    func configure(_ options: GlassOptions) {
        let edgeOpacity = options.tuning.edgeOpacity ?? LayeredGlass.defaultEdgeOpacity
        for overlay in overlays where overlay.alphaValue != edgeOpacity {
            overlay.alphaValue = edgeOpacity
        }
        for (tuner, view) in zip(tuners, subviews) {
            if let glass = view as? NSGlassEffectView {
                let tint = options.tuning.tint(for: tuner.kind).map(HexColor.nsColor)
                if glass.tintColor != tint { glass.tintColor = tint }
            }
            tuner.configure(
                refraction: options.refraction,
                reach: options.reach,
                overrides: options.tuning.overrides(for: tuner.kind)
            )
        }
    }

    override func layout() {
        super.layout()
        for view in subviews where view.frame != bounds {
            view.frame = bounds
        }
        for tuner in tuners { tuner.apply() }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        // The glass builds its backdrop layers shortly after it first appears.
        for delay in [0.0, 0.05, 0.3] {
            Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(delay))
                for tuner in self?.tuners ?? [] { tuner.apply() }
            }
        }
    }
}

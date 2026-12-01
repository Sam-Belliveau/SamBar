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
        /// Regular glass with the bright-edged variant over it at 60%.
        case regular
        /// The bright-edged clear variant alone.
        case clear
    }

    let kind: Kind
    let cornerRadius: CGFloat
    /// How strongly the glass bends what is behind it; 1 is AppKit's own amount.
    var refraction = 1.0
    /// Settings previews draw their own backdrop inside the window, so their
    /// glass must sample the window's content rather than what is behind it.
    var samplesWindowContent = false

    /// Private glass variant 19: clear glass with a fine bright edge.
    private static let brightEdgeVariant = 19

    private static let hasPrivateSetters: Bool = {
        let probe = NSGlassEffectView()
        return ["set_variant:", "set_backdropGroupName:"].allSatisfy { probe.responds(to: Selector($0)) }
    }()

    func makeNSView(context: Context) -> NSView {
        let stack = GlassStack()
        stack.refraction.factor = refraction
        for layer in layers {
            let glass = NSGlassEffectView()
            glass.cornerRadius = cornerRadius
            if let style = layer.style { glass.style = style }
            if let variant = layer.variant { glass.setValue(variant, forKey: "_variant") }
            glass.alphaValue = layer.opacity
            stack.addSubview(glass)
        }
        // In one backdrop group every layer samples what is behind the window,
        // not the glass layer beneath it.
        if Self.hasPrivateSetters && !samplesWindowContent {
            let group = UUID().uuidString
            for glass in stack.subviews { glass.setValue(group, forKey: "_backdropGroupName") }
        }
        return stack
    }

    func updateNSView(_ view: NSView, context: Context) {
        for case let glass as NSGlassEffectView in view.subviews where glass.cornerRadius != cornerRadius {
            glass.cornerRadius = cornerRadius
        }
        (view as? GlassStack)?.refraction.factor = refraction
    }

    private var layers: [(style: NSGlassEffectView.Style?, variant: Int?, opacity: CGFloat)] {
        guard Self.hasPrivateSetters else {
            return [(kind == .clear ? .clear : .regular, nil, 1)]
        }
        switch kind {
        case .regular: return [(nil, nil, 1), (nil, Self.brightEdgeVariant, 0.6)]
        case .clear: return [(nil, Self.brightEdgeVariant, 1)]
        }
    }
}

/// Glass layers stacked on top of one another, each filling the stack, with
/// their refraction tuned once AppKit has built the glass's layers.
private final class GlassStack: NSView {
    let refraction = GlassRefraction()

    override func layout() {
        super.layout()
        for view in subviews where view.frame != bounds {
            view.frame = bounds
        }
        refraction.attach(to: layer)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        // The glass builds its backdrop layers shortly after it first appears.
        for delay in [0.0, 0.05, 0.3] {
            Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(delay))
                guard let self else { return }
                refraction.attach(to: layer)
            }
        }
    }
}

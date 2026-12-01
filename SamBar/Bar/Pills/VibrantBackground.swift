import AppKit
import SwiftUI

/// A behind-window blur that always renders in its *active* state.
///
/// SamBar's bar windows never become key (they mustn't steal focus), and
/// SwiftUI's materials follow the window's active state, so they draw flatter
/// there. The Dock keeps its material active; this does the same with
/// `NSVisualEffectView`, masked to the pill's shape.
struct VibrantBackground: NSViewRepresentable {
    let cornerRadius: CGFloat
    let isNotch: Bool
    var blursWithinWindow = false

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.blendingMode = blursWithinWindow ? .withinWindow : .behindWindow
        view.state = .active
        view.material = .hudWindow
        return view
    }

    func updateNSView(_ view: NSVisualEffectView, context: Context) {
        view.maskImage = Self.mask(radius: cornerRadius, isNotch: isNotch)
    }

    /// A stretchable mask of the pill outline: rounded on top, and at the bottom too unless notched.
    static func mask(radius: CGFloat, isNotch: Bool) -> NSImage {
        let radius = max(radius, 0)
        let edge = radius * 2 + 1
        let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            pillPath(in: rect, radius: radius, roundsBottom: !isNotch).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }

    private static func pillPath(in rect: NSRect, radius: CGFloat, roundsBottom: Bool) -> NSBezierPath {
        let path = NSBezierPath()
        let bottom = roundsBottom ? radius : 0
        path.move(to: NSPoint(x: rect.minX + bottom, y: rect.minY))
        path.line(to: NSPoint(x: rect.maxX - bottom, y: rect.minY))
        corner(path, x: rect.maxX - bottom, y: rect.minY + bottom, radius: bottom, from: 270)
        path.line(to: NSPoint(x: rect.maxX, y: rect.maxY - radius))
        corner(path, x: rect.maxX - radius, y: rect.maxY - radius, radius: radius, from: 0)
        path.line(to: NSPoint(x: rect.minX + radius, y: rect.maxY))
        corner(path, x: rect.minX + radius, y: rect.maxY - radius, radius: radius, from: 90)
        path.line(to: NSPoint(x: rect.minX, y: rect.minY + bottom))
        corner(path, x: rect.minX + bottom, y: rect.minY + bottom, radius: bottom, from: 180)
        path.close()
        return path
    }

    /// A quarter-circle corner starting at `from` degrees; nothing for a square corner.
    private static func corner(_ path: NSBezierPath, x: CGFloat, y: CGFloat, radius: CGFloat, from start: CGFloat) {
        guard radius > 0 else { return }
        path.appendArc(withCenter: NSPoint(x: x, y: y), radius: radius, startAngle: start, endAngle: start + 90)
    }
}

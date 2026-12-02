import CoreGraphics

/// Splits a row of targets so every point belongs to the closest one: a
/// one-dimensional Voronoi partition. The border between two neighbours is the
/// middle of the gap between them, and padding counts toward the nearer target.
enum NearestTarget {
    /// The target whose frame is horizontally closest to `x`; the first wins ties.
    static func find<Target>(x: CGFloat, among targets: [(Target, CGRect)]) -> Target? {
        var best: (target: Target, distance: CGFloat)?
        for (target, frame) in targets {
            let distance = max(frame.minX - x, 0, x - frame.maxX)
            if best.map({ distance < $0.distance }) ?? true {
                best = (target, distance)
            }
        }
        return best?.target
    }
}

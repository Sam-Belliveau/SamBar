import SwiftUI

/// A single line of text, as wide as it needs up to `maxWidth`. When it is wider,
/// it scrolls right to reveal its end, scrolls back, and rests — instead of
/// being cut off.
///
/// Each leg is one animation with a rest between, so the bar idles (and costs
/// nothing) most of the time.
struct MarqueeText: View {
    let text: String
    let font: FontSpec
    let maxWidth: CGFloat
    let mode: MarqueeMode
    /// Points per second.
    let speed: Double

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var offset: CGFloat = 0
    @State private var isHovered = false

    /// Seconds at the start before scrolling, and at the end before scrolling back.
    private let restAtStart = 2.5
    private let restAtEnd = 1.0

    var body: some View {
        let textWidth = TextMeasurer.width(of: text, font: font)
        let width = min(textWidth, maxWidth)
        let travel = max(textWidth - maxWidth, 0)
        Text(text)
            .lineLimit(1)
            .truncationMode(.tail)
            .fixedSize(horizontal: effectiveMode != .off, vertical: false)
            .offset(x: offset)
            .frame(width: width, alignment: .leading)
            .clipped()
            .mask(EdgeFadeMask(leading: offset < 0, trailing: travel > 0 && offset == 0, length: 8))
            .onHover { isHovered = $0 }
            .task(id: ScrollKey(text: text, travel: travel, speed: speed, mode: effectiveMode, hovered: isHovered)) {
                await scrollBackAndForth(travel: travel)
            }
    }

    private func scrollBackAndForth(travel: CGFloat) async {
        move(to: 0, duration: nil)
        let mode = effectiveMode
        guard travel > 0, mode == .always || (mode == .onHover && isHovered) else { return }
        let duration = Double(travel) / max(speed, 1)
        do {
            if mode == .always { try await Task.sleep(for: .seconds(restAtStart)) }
            while true {
                move(to: -travel, duration: duration)
                try await Task.sleep(for: .seconds(duration + restAtEnd))
                move(to: 0, duration: duration)
                try await Task.sleep(for: .seconds(duration + restAtStart))
            }
        } catch {
            move(to: 0, duration: nil)
        }
    }

    /// Reduce Motion turns scrolling off; the tooltip still shows the whole title.
    private var effectiveMode: MarqueeMode {
        reduceMotion ? .off : mode
    }

    private func move(to target: CGFloat, duration: Double?) {
        if let duration {
            withAnimation(.easeInOut(duration: duration)) { offset = target }
        } else {
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction) { offset = target }
        }
    }

    private struct ScrollKey: Hashable {
        let text: String
        let travel: CGFloat
        let speed: Double
        let mode: MarqueeMode
        let hovered: Bool
    }
}

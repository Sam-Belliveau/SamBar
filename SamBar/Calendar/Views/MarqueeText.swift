import SwiftUI

/// A single line of text that, when wider than `maxWidth`, scrolls through its
/// full contents, rests, and repeats — instead of being cut off mid-title.
///
/// Scrolling is driven by one animation per cycle with a pause between, so
/// the bar idles (and costs nothing) most of the time.
struct MarqueeText: View {
    let text: String
    let font: FontSpec
    let maxWidth: CGFloat
    let mode: MarqueeMode
    /// Points per second.
    let speed: Double
    /// Seconds to rest between scrolls.
    let pause: Double

    @State private var offset: CGFloat = 0
    @State private var isHovered = false

    private let gap: CGFloat = 28

    var body: some View {
        let width = TextMeasurer.width(of: text, font: font)
        if width <= maxWidth || mode == .off {
            Text(text)
                .font(font.font)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: maxWidth, alignment: .leading)
                .fixedSize(horizontal: width <= maxWidth, vertical: false)
        } else {
            scrolling(textWidth: width)
        }
    }

    private func scrolling(textWidth: CGFloat) -> some View {
        HStack(spacing: gap) {
            Text(text)
            Text(text)
        }
        .font(font.font)
        .lineLimit(1)
        .fixedSize()
        .offset(x: offset)
        .frame(width: maxWidth, alignment: .leading)
        .clipped()
        .mask(EdgeFade(width: maxWidth))
        .onHover { isHovered = $0 }
        .task(id: ScrollKey(text: text, width: textWidth, speed: speed, pause: pause, mode: mode, hovered: isHovered)) {
            await scrollRepeatedly(distance: textWidth + gap)
        }
    }

    private func scrollRepeatedly(distance: CGFloat) async {
        resetOffset()
        guard mode == .always || isHovered else { return }
        let duration = Double(distance) / max(speed, 1)
        do {
            if mode == .always { try await Task.sleep(for: .seconds(pause)) }
            while true {
                withAnimation(.linear(duration: duration)) { offset = -distance }
                try await Task.sleep(for: .seconds(duration))
                resetOffset()
                try await Task.sleep(for: .seconds(pause))
            }
        } catch {
            resetOffset()
        }
    }

    /// Jumps back to the start. The second copy of the text sits exactly where
    /// the first began, so the jump is invisible.
    private func resetOffset() {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { offset = 0 }
    }

    private struct ScrollKey: Hashable {
        let text: String
        let width: CGFloat
        let speed: Double
        let pause: Double
        let mode: MarqueeMode
        let hovered: Bool
    }
}

/// Fades the marquee's left and right edges instead of hard-clipping them.
private struct EdgeFade: View {
    let width: CGFloat

    var body: some View {
        let fade = min(10, width / 6) / max(width, 1)
        LinearGradient(
            stops: [
                .init(color: .clear, location: 0),
                .init(color: .black, location: fade),
                .init(color: .black, location: 1 - fade),
                .init(color: .clear, location: 1),
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

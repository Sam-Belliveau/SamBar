import SwiftUI

/// Drawn icons for settings no SF Symbol describes. Each one is a tiny picture
/// of pills with the part the setting changes highlighted in the accent color.
enum SettingGlyph {
    case spacing
    case horizontalPadding
    case verticalPadding
    case bottomGap
    case roundness
    case titleWidth
    case iconSize
    case innerPills
    case outline
    case marquee
}

struct SettingGlyphView: View {
    let glyph: SettingGlyph

    private let stroke = StrokeStyle(lineWidth: 1.2)

    var body: some View {
        drawing
            .frame(width: 20, height: 14)
            .foregroundStyle(.primary)
    }

    @ViewBuilder private var drawing: some View {
        switch glyph {
        case .spacing: spacing
        case .horizontalPadding: padding(.beside)
        case .verticalPadding: padding(.above)
        case .bottomGap: bottomGap
        case .roundness: roundness
        case .titleWidth: titleWidth
        case .iconSize: iconSize
        case .innerPills: innerPills
        case .outline: outline
        case .marquee: marquee
        }
    }

    /// Two pills with the gap between them highlighted.
    private var spacing: some View {
        HStack(spacing: 0) {
            Capsule().stroke(style: stroke).frame(width: 7, height: 12)
            Rectangle().fill(Color.accentColor).frame(width: 4, height: 2)
            Capsule().stroke(style: stroke).frame(width: 7, height: 12)
        }
    }

    private enum PaddingBand { case beside, above }

    /// A pill and its content, with only the padding being set highlighted:
    /// the bands beside the content, or the band above it.
    private func padding(_ band: PaddingBand) -> some View {
        ZStack {
            Capsule().stroke(style: stroke)
            HStack(spacing: 1) {
                if band == .beside { Rectangle().fill(Color.accentColor).frame(width: 2.5) }
                VStack(spacing: 1) {
                    if band == .above { Rectangle().fill(Color.accentColor).frame(height: 2.5) }
                    RoundedRectangle(cornerRadius: 1).fill(.primary.opacity(0.6))
                }
                if band == .beside { Rectangle().fill(Color.accentColor).frame(width: 2.5) }
            }
            .padding(.horizontal, band == .beside ? 3 : 5)
            .padding(.top, band == .above ? 2 : 3)
            .padding(.bottom, 3)
        }
    }

    /// A pill above the screen's edge, with the gap between them highlighted.
    private var bottomGap: some View {
        VStack(spacing: 0) {
            Capsule().stroke(style: stroke).frame(width: 16, height: 8)
            Rectangle().fill(Color.accentColor).frame(width: 2, height: 4)
            Rectangle().fill(.primary).frame(height: 1.2)
        }
    }

    /// A corner whose curve is highlighted.
    private var roundness: some View {
        ZStack {
            UnevenRoundedRectangle(topLeadingRadius: 7)
                .stroke(style: stroke)
                .padding(.trailing, -4)
                .padding(.bottom, -4)
            Circle()
                .trim(from: 0.5, to: 0.75)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .frame(width: 14, height: 14)
                .offset(x: 0, y: 0)
                .frame(width: 20, height: 14, alignment: .topLeading)
        }
        .clipped()
    }

    /// Text lines with a width bracket under them.
    private var titleWidth: some View {
        VStack(alignment: .leading, spacing: 2.5) {
            Capsule().frame(width: 16, height: 2)
            Capsule().frame(width: 11, height: 2)
            HStack(spacing: 0) {
                Rectangle().frame(width: 1.2, height: 4)
                Rectangle().frame(height: 1.2)
                Rectangle().frame(width: 1.2, height: 4)
            }
            .foregroundStyle(Color.accentColor)
        }
    }

    /// A small and a large app tile.
    private var iconSize: some View {
        HStack(alignment: .bottom, spacing: 2) {
            RoundedRectangle(cornerRadius: 2).stroke(style: stroke).frame(width: 6, height: 6)
            RoundedRectangle(cornerRadius: 3).fill(Color.accentColor).frame(width: 11, height: 11)
        }
    }

    /// An outer pill with a filled inner pill at its leading end.
    private var innerPills: some View {
        ZStack(alignment: .leading) {
            Capsule().stroke(style: stroke)
            Capsule().fill(Color.accentColor).frame(width: 10)
        }
    }

    /// A pill whose outline is highlighted.
    private var outline: some View {
        Capsule().stroke(Color.accentColor, lineWidth: 2).padding(1)
    }

    /// A line of text with arrows both ways.
    private var marquee: some View {
        VStack(spacing: 2) {
            Capsule().frame(width: 14, height: 2)
            HStack(spacing: 3) {
                Image(systemName: "arrowtriangle.left.fill")
                Image(systemName: "arrowtriangle.right.fill")
            }
            .font(.system(size: 5))
            .foregroundStyle(Color.accentColor)
        }
    }
}

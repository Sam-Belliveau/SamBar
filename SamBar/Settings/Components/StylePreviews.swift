import SwiftUI

/// A stand-in desktop for the style previews: a colourful wallpaper above the
/// black bezel, like the bottom of a real display.
struct PreviewBackdrop: View {
    var body: some View {
        LinearGradient(
            colors: [.indigo, .blue, .teal, .orange],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(alignment: .topLeading) {
            Circle().fill(.pink.opacity(0.7)).frame(width: 40).offset(x: 18, y: 6)
        }
    }
}

/// A miniature pill drawn with the real material code.
struct PreviewPill: View {
    let placement: PillPlacement
    let material: PillMaterial

    @Environment(StyleSettings.self) private var style

    var body: some View {
        let height: CGFloat = 18
        let shape = PillShape(placement: placement, cornerRadius: style.cornerRoundness * height / 2)
        HStack(spacing: 4) {
            Text("⌘1").font(.system(size: 9, weight: .bold))
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 2.5).fill(.white.opacity(0.85)).frame(width: 10, height: 10)
            }
        }
        .foregroundStyle(style.usesAutomaticTextColor ? Color.white : HexColor.color(style.primaryTextHex))
        .padding(.horizontal, 8)
        .frame(height: height)
        .modifier(PillMaterialFill(material: material, tint: HexColor.color(style.tintHex), shape: shape))
    }
}

/// Where pills sit: on the screen edge or lifted off it.
struct PlacementPreview: View {
    let placement: PillPlacement

    var body: some View {
        PreviewBackdrop()
            .overlay(alignment: .bottom) {
                PreviewPill(placement: placement, material: .glass)
                    .padding(.bottom, placement == .notch ? 0 : 6)
            }
    }
}

/// What a material looks like over a busy wallpaper.
struct MaterialPreview: View {
    let material: PillMaterial

    @Environment(StyleSettings.self) private var style

    var body: some View {
        PreviewBackdrop()
            .overlay(alignment: .bottom) {
                PreviewPill(placement: style.placement, material: material)
                    .padding(.bottom, style.placement == .notch ? 0 : 6)
            }
    }
}

/// "▢ ▢ ▢ ▢ ⋯": how many icons show before the rest collapse.
struct IconCollapsePreview: View {
    let count: Int

    private let colors: [Color] = [.blue, .green, .orange, .pink, .purple, .teal, .red, .yellow]

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0..<count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(colors[index % colors.count].gradient)
                    .frame(width: 14, height: 14)
            }
            Image(systemName: "ellipsis").foregroundStyle(.secondary)
        }
    }
}

import SwiftUI

/// The backdrop for style previews: the bottom strip of the user's own
/// wallpaper, where the bar really sits, so materials can be judged against
/// real detail. Falls back to a gradient until (or if) it loads.
struct PreviewBackdrop: View {
    @State private var wallpaper: CGImage?

    var body: some View {
        ZStack {
            LinearGradient(colors: [.indigo, .blue, .teal, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
            if let wallpaper {
                Image(decorative: wallpaper, scale: 1)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .clipped()
            }
        }
        .task { wallpaper = await WallpaperThumbnail.shared.image() }
    }
}

/// A miniature pill drawn with the real material code.
struct PreviewPill: View {
    let placement: PillPlacement
    let material: PillMaterial

    @Environment(StyleSettings.self) private var style

    var body: some View {
        let height: CGFloat = 22
        let shape = PillShape(placement: placement, cornerRadius: style.cornerRoundness * height / 2)
        HStack(spacing: 4) {
            Text("⌘1").font(.system(size: 9, weight: .bold))
            ForEach([Color.blue, .green, .orange], id: \.self) { color in
                RoundedRectangle(cornerRadius: 3).fill(color.gradient).frame(width: 14, height: 14)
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

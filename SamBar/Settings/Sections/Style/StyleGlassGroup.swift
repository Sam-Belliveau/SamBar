import SwiftUI

/// Tuning for SamBar Glass, shown only while it is the chosen material.
struct StyleGlassGroup: View {
    @Environment(StyleSettings.self) private var style
    @Environment(PermissionsModel.self) private var permissions

    var body: some View {
        @Bindable var style = style
        if style.material == .samBarGlass {
            SettingsGroup("SamBar Glass", systemImage: "drop.halffull") {
                if !permissions.hasScreenCapture {
                    PermissionRow(
                        title: "Screen Recording",
                        systemImage: "rectangle.dashed.badge.record",
                        explanation: "Needed to see what is behind the bar. Until then, Apple's glass is used.",
                        isGranted: false,
                        grant: ScreenCapturePermission.request
                    )
                }
                SettingsSlider(
                    title: "Refraction",
                    icon: "circle.dotted.circle",
                    value: $style.glassRefraction,
                    range: 0...1,
                    step: 0.05,
                    unit: .percent
                )
                SettingsSlider(title: "Frost", icon: "snowflake", value: $style.glassFrost, range: 0...6, step: 0.25)
                SettingsSlider(
                    title: "Highlight",
                    icon: "sun.max",
                    value: $style.glassHighlight,
                    range: 0...1,
                    step: 0.05,
                    unit: .percent
                )
                SettingsSlider(
                    title: "Dispersion",
                    icon: "rainbow",
                    value: $style.glassDispersion,
                    range: 0...1,
                    step: 0.05,
                    unit: .percent
                )
            }
        }
    }
}

import SwiftUI

/// How event titles are laid out and scrolled.
struct StyleEventsGroup: View {
    @Environment(StyleSettings.self) private var style

    var body: some View {
        @Bindable var style = style
        SettingsGroup("Calendar Events", systemImage: "calendar.day.timeline.left") {
            SettingsSlider(
                title: "Maximum title width",
                icon: .glyph(.titleWidth),
                value: $style.maxEventTitleWidth,
                range: 60...320
            )
            Picker(selection: $style.marqueeMode) {
                ForEach(MarqueeMode.allCases) { Text($0.title).tag($0) }
            } label: {
                Label("Scroll long titles", icon: .glyph(.marquee))
            }
            if style.marqueeMode != .off {
                SettingsSlider(
                    title: "Scroll speed",
                    icon: "gauge.with.dots.needle.33percent",
                    value: $style.marqueeSpeed,
                    range: 10...120,
                    unit: .pointsPerSecond
                )
            }
        }
    }
}

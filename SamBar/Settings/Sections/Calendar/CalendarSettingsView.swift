import SwiftUI

/// Where events come from and how their times read. How they look is in Style.
struct CalendarSettingsView: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        SettingsPage {
            SettingsGroup("Events", systemImage: "calendar") {
                Toggle(isOn: $settings.isEnabled) {
                    Label("Show upcoming events", systemImage: "calendar.day.timeline.right")
                }
            }
            // Everything below depends on events being shown at all.
            Group {
                CalendarSourcesSection()
                CalendarListSection()
                CalendarFormatGroup()
                CalendarAdvancedGroup()
            }
            .disabled(!settings.isEnabled)
        }
    }
}

/// How times are written and what a click opens.
private struct CalendarFormatGroup: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        SettingsGroup("Format", systemImage: "clock") {
            SettingsPicker(title: "Time format", icon: "clock", selection: $settings.timeStyle)
            SettingsPicker(title: "Clock", icon: "24.circle", selection: $settings.clockFormat)
            SettingsPicker(
                title: "Clicking an event opens",
                icon: "cursorarrow.click",
                selection: $settings.clickAction
            )
        }
    }
}

/// Rarely changed knobs, collapsed by default.
private struct CalendarAdvancedGroup: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        SettingsGroup("Advanced", systemImage: "slider.horizontal.3", startsExpanded: false) {
            SettingsNumberRow(
                title: "Show at most",
                icon: "number",
                value: $settings.maxEvents,
                range: 1...30,
                unit: "events"
            )
            SettingsNumberRow(
                title: "Look ahead",
                icon: "calendar.badge.clock",
                value: $settings.lookaheadDays,
                range: 1...60,
                unit: "days"
            )
            Toggle(isOn: $settings.includesAllDayEvents) {
                Label("Include all-day events", systemImage: "sun.max")
            }
            SettingsMinutesPicker(
                title: "Count down within",
                icon: "timer",
                minutes: $settings.relativeWindowMinutes
            )
            SettingsMinutesPicker(
                title: "Outline events within",
                icon: "calendar.badge.exclamationmark",
                minutes: $settings.highlightMinutes
            )
            SettingsSlider(
                title: "Refresh every",
                icon: "arrow.clockwise",
                value: $settings.refreshMinutes.asSeconds,
                range: 30...900,
                step: 30,
                unit: .duration
            )
            SettingsTextRow(
                title: "Google OAuth client ID",
                icon: "key",
                prompt: "…apps.googleusercontent.com",
                text: $settings.googleClientID
            )
        }
    }
}

private extension Binding where Value == Double {
    /// Shows a value stored in minutes as seconds.
    var asSeconds: Binding<Double> {
        Binding<Double>(get: { wrappedValue * 60 }, set: { wrappedValue = $0 / 60 })
    }
}

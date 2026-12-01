import SwiftUI

/// Where events come from and how their times read. How they look is in Style.
struct CalendarSettingsView: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        SettingsPage {
            SettingsGroup("Events", systemImage: "calendar") {
                Toggle(isOn: $settings.isEnabled) {
                    Label("Show upcoming events", systemImage: "eye")
                }
            }
            CalendarSourcesSection()
            CalendarListSection()
            CalendarFormatGroup()
            CalendarAdvancedGroup()
        }
    }
}

/// How times are written and what a click opens.
private struct CalendarFormatGroup: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        SettingsGroup("Format", systemImage: "clock") {
            SettingsPicker(title: "Time", icon: "hourglass", selection: $settings.timeStyle)
            Toggle(isOn: $settings.uses24HourClock) {
                Label("24-hour clock", systemImage: "24.circle")
            }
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
            SettingsCounter(
                title: "Show at most \(settings.maxEvents) events",
                icon: "number",
                value: $settings.maxEvents,
                range: 1...30
            )
            SettingsCounter(
                title: "Look ahead \(settings.lookaheadDays) days",
                icon: "calendar.badge.clock",
                value: $settings.lookaheadDays,
                range: 1...60
            )
            Toggle(isOn: $settings.includesAllDayEvents) {
                Label("Include all-day events", systemImage: "sun.max")
            }
            SettingsCounter(
                title: "Count down within \(settings.relativeWindowMinutes) min",
                icon: "timer",
                value: $settings.relativeWindowMinutes,
                range: 0...720,
                step: 15
            )
            SettingsCounter(
                title: "Outline events within \(settings.highlightMinutes) min",
                icon: "capsule",
                value: $settings.highlightMinutes,
                range: 0...720,
                step: 15
            )
            SettingsSlider(
                title: "Refresh every",
                icon: "arrow.clockwise",
                value: $settings.refreshMinutes.asSeconds,
                range: 30...900,
                step: 30,
                unit: .seconds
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

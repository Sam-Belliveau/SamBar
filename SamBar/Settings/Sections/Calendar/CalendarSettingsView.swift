import SwiftUI

/// Where events come from and how their times read. How they look is in Style.
struct CalendarSettingsView: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Form {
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
            Picker(selection: $settings.timeStyle) {
                ForEach(EventTimeStyle.allCases) { Text($0.title).tag($0) }
            } label: {
                Label("Time", systemImage: "hourglass")
            }
            Toggle(isOn: $settings.uses24HourClock) {
                Label("24-hour clock", systemImage: "24.circle")
            }
            Picker(selection: $settings.clickAction) {
                ForEach(CalendarClickAction.allCases) { Text($0.title).tag($0) }
            } label: {
                Label("Clicking an event opens", systemImage: "cursorarrow.click")
            }
        }
    }
}

/// Rarely changed knobs, collapsed by default.
private struct CalendarAdvancedGroup: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        SettingsGroup("Advanced", systemImage: "slider.horizontal.3", startsExpanded: false) {
            Stepper(value: $settings.maxEvents, in: 1...30) {
                Label("Show at most \(settings.maxEvents) events", systemImage: "number")
            }
            Stepper(value: $settings.lookaheadDays, in: 1...60) {
                Label("Look ahead \(settings.lookaheadDays) days", systemImage: "calendar.badge.clock")
            }
            Toggle(isOn: $settings.includesAllDayEvents) {
                Label("Include all-day events", systemImage: "sun.max")
            }
            Stepper(value: $settings.relativeWindowMinutes, in: 0...720, step: 15) {
                Label("Count down within \(settings.relativeWindowMinutes) min", systemImage: "timer")
            }
            Stepper(value: $settings.highlightMinutes, in: 0...720, step: 15) {
                Label("Outline events within \(settings.highlightMinutes) min", systemImage: "capsule")
            }
            SettingsSlider(
                title: "Refresh every",
                icon: "arrow.clockwise",
                value: $settings.refreshMinutes.asSeconds,
                range: 30...900,
                step: 30,
                unit: .seconds
            )
            TextField(text: $settings.googleClientID, prompt: Text("…apps.googleusercontent.com")) {
                Label("Google OAuth client ID", systemImage: "key")
            }
            .font(.body.monospaced())
        }
    }
}

private extension Binding where Value == Double {
    /// Shows a value stored in minutes as seconds.
    var asSeconds: Binding<Double> {
        Binding<Double>(get: { wrappedValue * 60 }, set: { wrappedValue = $0 / 60 })
    }
}

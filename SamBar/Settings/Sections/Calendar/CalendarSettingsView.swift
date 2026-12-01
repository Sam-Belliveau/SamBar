import SwiftUI

/// Event sources, which calendars show, and how events are written.
struct CalendarSettingsView: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Form {
            Section {
                Toggle("Show upcoming events", isOn: $settings.isEnabled)
            }
            CalendarSourcesSection()
            CalendarListSection()
            Section("Text") {
                FontFamilyPicker(title: "Font", family: $settings.fontFamily)
                SettingsSlider(title: "Font size", value: $settings.fontSize, range: 9...24)
                SettingsSlider(title: "Title length", value: $settings.maxTitleWidth, range: 40...400)
                Picker("Scroll long titles", selection: $settings.marqueeMode) {
                    ForEach(MarqueeMode.allCases) { Text($0.title).tag($0) }
                }
            }
            Section("Date Formatting") {
                Picker("Time", selection: $settings.timeStyle) {
                    ForEach(EventTimeStyle.allCases) { Text($0.title).tag($0) }
                }
                Toggle("24-hour clock", isOn: $settings.uses24HourClock)
                Picker("Clicking an event opens", selection: $settings.clickAction) {
                    ForEach(CalendarClickAction.allCases) { Text($0.title).tag($0) }
                }
            }
            Section {
                DisclosureGroup("Advanced") { CalendarAdvancedSettings() }
            }
        }
    }
}

/// Rarely changed knobs, grouped so the main page stays short.
private struct CalendarAdvancedSettings: View {
    @Environment(CalendarSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        Stepper("Show at most \(settings.maxEvents) events", value: $settings.maxEvents, in: 1...30)
        Stepper("Look ahead \(settings.lookaheadDays) days", value: $settings.lookaheadDays, in: 1...60)
        Toggle("Include all-day events", isOn: $settings.includesAllDayEvents)
        Stepper(
            "Relative times within \(settings.relativeWindowMinutes) min",
            value: $settings.relativeWindowMinutes,
            in: 0...720,
            step: 15
        )
        Stepper(
            "Highlight events within \(settings.highlightMinutes) min",
            value: $settings.highlightMinutes,
            in: 0...720,
            step: 15
        )
        Picker("Title weight", selection: $settings.titleWeight) {
            ForEach(FontWeight.allCases) { Text($0.title).tag($0) }
        }
        Picker("Time weight", selection: $settings.timeWeight) {
            ForEach(FontWeight.allCases) { Text($0.title).tag($0) }
        }
        SettingsSlider(title: "Scroll speed", value: $settings.marqueeSpeed, range: 10...120, unit: "pt/s")
        SettingsSlider(
            title: "Pause between scrolls",
            value: $settings.marqueePause,
            range: 0...10,
            step: 0.5,
            unit: "s"
        )
        SettingsSlider(title: "Refresh every", value: $settings.refreshMinutes, range: 0.5...15, step: 0.5, unit: "min")
        TextField("Google OAuth client ID", text: $settings.googleClientID, prompt: Text("…apps.googleusercontent.com"))
            .font(.body.monospaced())
    }
}

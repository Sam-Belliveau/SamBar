import SwiftUI

/// macOS calendars and the optional direct Google sign-in.
struct CalendarSourcesSection: View {
    @Environment(CalendarSettings.self) private var settings
    @Environment(PermissionsModel.self) private var permissions
    @Environment(GoogleAccount.self) private var google

    var body: some View {
        @Bindable var settings = settings
        SettingsGroup("Sources", systemImage: "tray.2", footer: footer) {
            Toggle(isOn: $settings.usesSystemCalendars) {
                Label("Calendars on this Mac", systemImage: "laptopcomputer")
            }
            if settings.usesSystemCalendars && !permissions.hasCalendarAccess {
                Button("Allow Calendar Access…") { Task { await permissions.requestCalendarAccess() } }
            }
            Toggle(isOn: $settings.usesGoogleCalendar) {
                Label("Google Calendar", systemImage: "globe")
            }
            if settings.usesGoogleCalendar { googleAccountRow }
        }
    }

    @ViewBuilder private var googleAccountRow: some View {
        if google.isSignedIn {
            LabeledContent(google.email ?? "Signed in") {
                Button("Sign Out", action: google.signOut)
            }
        } else {
            LabeledContent("Not signed in") {
                Button("Sign in with Google") {
                    Task { await google.signIn(clientID: settings.googleClientID) }
                }
                .disabled(settings.googleClientID.isEmpty || google.isSigningIn)
            }
            if let error = google.lastError {
                Text(error).foregroundStyle(.red)
            }
        }
    }

    private var footer: String {
        guard settings.usesGoogleCalendar, settings.googleClientID.isEmpty else {
            return "Google accounts added in System Settings → Internet Accounts already appear "
                + "under Calendars on this Mac."
        }
        return "Direct Google sign-in needs an OAuth client ID (type iOS) from console.cloud.google.com — "
            + "paste it under Advanced below. See the README for the two-minute setup."
    }
}

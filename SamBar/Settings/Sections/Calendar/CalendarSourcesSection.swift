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
                LabeledContent {
                    Button("Allow…") { Task { await permissions.requestCalendarAccess() } }
                } label: {
                    Label("Calendar access is off", systemImage: "exclamationmark.triangle")
                }
            }
            Toggle(isOn: $settings.usesGoogleCalendar) {
                Label("Google Calendar", systemImage: "globe")
            }
            if settings.usesGoogleCalendar { googleAccountRow }
        }
    }

    @ViewBuilder private var googleAccountRow: some View {
        if google.isSignedIn {
            LabeledContent {
                Button("Sign Out", action: google.signOut)
            } label: {
                Label(google.email ?? "Signed in", systemImage: "person.crop.circle.badge.checkmark")
            }
        } else {
            LabeledContent {
                Button("Sign in with Google") {
                    Task { await google.signIn(clientID: settings.googleClientID) }
                }
                .disabled(settings.googleClientID.isEmpty || google.isSigningIn)
            } label: {
                Label("Not signed in", systemImage: "person.crop.circle")
            }
            if let error = google.lastError {
                Text(error).foregroundStyle(.red).textSelection(.enabled)
            }
        }
    }

    private var footer: String {
        guard settings.usesGoogleCalendar, settings.googleClientID.isEmpty else {
            return "Google accounts added in System Settings > Internet Accounts already appear "
                + "under Calendars on this Mac."
        }
        return "Direct Google sign-in needs an OAuth client ID (type iOS) from console.cloud.google.com — "
            + "paste it under Advanced below. See the README for the two-minute setup."
    }
}

import SwiftUI

/// macOS calendars and the optional direct Google sign-in.
struct CalendarSourcesSection: View {
    @Environment(CalendarSettings.self) private var settings
    @Environment(PermissionsModel.self) private var permissions
    @Environment(GoogleAccount.self) private var google

    var body: some View {
        @Bindable var settings = settings
        Section {
            Toggle("Calendars on this Mac", isOn: $settings.usesSystemCalendars)
            if settings.usesSystemCalendars && !permissions.hasCalendarAccess {
                Button("Allow Calendar Access…") { Task { await permissions.requestCalendarAccess() } }
            }
            Toggle("Google Calendar", isOn: $settings.usesGoogleCalendar)
            if settings.usesGoogleCalendar { googleAccountRow }
        } header: {
            Text("Sources")
        } footer: {
            Text(footer)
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

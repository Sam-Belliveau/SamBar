# SamBar

A Liquid Glass bar along the bottom of the screen that shows which apps are open
on which desktop, and what is coming up on your calendar. It complements the
macOS menu bar rather than replacing it, and is a native SwiftUI rewrite of a
SketchyBar setup.

- **Desktops**: one glass pill per Mission Control desktop, labelled with its
  real shortcut (`⌘1`, `⌘⇧1`, …) and showing the real icons of the apps on it.
  Click a desktop to switch to it; click an icon to jump to that window.
- **Visiting windows**: a red dot marks an app whose window is on a different
  desktop than the one Desktop Assignments puts it on.
- **Calendar**: upcoming events fill the rest of the bar, as many as fit. Long
  titles scroll instead of being cut off. Click one to open it in Calendar or
  in Google Calendar.
- **Desktop Assignments**: an editor for "which apps live on which desktop",
  with per-app and regular-expression rules. Drag apps between desktops. Kept in
  sync with macOS's own *Assign To Desktop* table.
- **Rectangle / Rectangle Pro**: window gaps follow the bar's own spacing, so
  maximised windows stop just above it.
- **SamBar Glass**: an optional shader material. A Metal shader refracts a
  live capture of the strip behind the bar, with rim lensing, dispersion,
  frost and a specular edge. Apple's own Liquid Glass, clear glass, frosted
  and solid materials are also available.
- **Everything is a setting**, stored in SwiftData and (optionally) synced
  through iCloud. Right-click the bar for *Open at Login* and *More Bar Settings…*.

## Building

Requires Xcode 26 or newer (Swift 6, macOS 26 SDK), plus
`brew install xcodegen swiftlint`.

```sh
make open      # generate SamBar.xcodeproj and open it in Xcode
make install   # build Release, copy to /Applications, launch
make test      # unit tests
make lint      # SwiftLint, strict
```

The Xcode project is generated from `project.yml` and not committed; all build
settings live in `Configuration/*.xcconfig`.

### Signing and iCloud

`Configuration/Base.xcconfig` signs with the development team and the iCloud
entitlement. Creating its provisioning profile needs a current Apple Developer
Program License Agreement. Until then, a gitignored `Configuration/Local.xcconfig`
can switch to the entitlements without iCloud (settings then stay on this Mac):

```
CODE_SIGN_ENTITLEMENTS = SamBar/Resources/SamBar-Unprovisioned.entitlements
CODE_SIGN_STYLE = Manual
```

### Releases

Tag a version and push the tag; GitHub Actions builds it, zips the app, and
publishes a release whose notes are grouped from the Conventional Commit
subjects since the previous tag (`Scripts/changelog.sh`).

```sh
make tag VERSION=1.0.0
git push origin v1.0.0
```

Without secrets the release is ad-hoc signed. To sign it with your certificate,
add `SIGNING_CERTIFICATE_P12` (base64 of an exported `.p12`) and
`SIGNING_CERTIFICATE_PASSWORD` as repository secrets. Builds signed only with a
development certificate still need *Open* from the Finder context menu the first
time; skipping that needs a Developer ID certificate and notarization.

## Permissions

| Permission    | Used for                                                                 |
| ------------- | ------------------------------------------------------------------------ |
| Accessibility | Pressing the desktop's Mission Control shortcut; raising a chosen window |
| Calendars     | Reading events from calendars configured on this Mac                     |
| Screen Recording | Only for SamBar Glass: capturing the strip of screen behind the bar   |

All three can be granted from *Settings → Application*. SamBar Glass falls
back to Apple's glass until Screen Recording is allowed.

## Google Calendar

Google accounts added under *System Settings → Internet Accounts* already show
up as calendars on this Mac, so no sign-in is needed for them. To read Google
Calendar directly instead:

1. In [Google Cloud Console](https://console.cloud.google.com/), enable the
   **Google Calendar API** and create an OAuth client ID of type **iOS**
   (it works for macOS apps and needs no client secret).
2. Paste the client ID into *Settings → Calendar → Advanced*.
3. Turn on *Google Calendar* and click **Sign in with Google**.

Tokens are kept in the login Keychain, never in SwiftData or iCloud.

## Architecture

```
SamBar/
├── App/            composition root: creates services, wires them, injects the environment
├── Shared/         small generic helpers (logging, colors, fonts, text measuring, debouncing)
├── Persistence/    SwiftData models, the settings store, schema versions
├── System/         thin wrappers over macOS: SkyLight, window list, Accessibility,
│                   keyboard shortcuts, Mission Control prefs, Rectangle, login item
├── Bar/            the bar windows, pill drawing (Pills/), layout metrics, context menu
├── Desktops/       monitoring (background actor), icons, navigation, desktop pill views
├── Assignments/    rule resolution, installed-app catalog, sync with macOS
├── Calendar/       sources (EventKit, Google), service actor, formatting, fitting, views
├── Integrations/   keeping Rectangle in step with the bar
└── Settings/       the settings window: one folder per page, shared components
```

- **One source of truth.** Settings are `@Model` objects in one SwiftData
  store. Views read them straight from the environment, so a change in the
  settings window redraws only what depends on it, in the same frame.
- **Background work in actors.** Window scanning (`DesktopMonitor`), calendar
  fetching (`CalendarService`, one actor per source) and icon rendering
  (`AppIconLoader`) run off the main thread. They publish immutable, `Equatable`
  snapshots, and the UI only updates when a snapshot actually differs.
- **Event-driven, with a safety net.** Workspace notifications trigger an
  immediate rescan. A light poll catches what macOS doesn't announce (window
  moves, new windows), which also makes the bar recover from any missed event
  on its own.
- **Strict by default.** Swift 6 language mode with complete concurrency
  checking, strict memory safety (the few unsafe calls are marked and confined
  to `System/`), warnings as errors, and SwiftLint in strict mode on every build.

## Limitations

- **Moving windows between desktops by dragging their icons isn't possible.**
  macOS 27's WindowServer rejects moving another app's window to a different
  desktop unless SIP is disabled (tested with both `SLSMoveWindowsToManagedSpace`
  and the compat-ID workaround). Dragging in *Desktop Assignments* changes where
  an app belongs instead.
- Which desktop a window is on comes from the private SkyLight framework, as in
  SketchyBar, yabai and AeroSpace. Symbols are resolved at runtime, so if a
  future macOS removes one, the bar reports it rather than crashing.

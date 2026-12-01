import SwiftUI

/// Show/hide switches for every calendar the enabled sources offer, by account.
struct CalendarListSection: View {
    @Environment(CalendarSettings.self) private var settings
    @Environment(CalendarModel.self) private var model

    var body: some View {
        let calendars = model.feed.calendars
        if !calendars.isEmpty {
            SettingsGroup("Calendars", systemImage: "list.bullet") {
                ForEach(accounts(calendars), id: \.self) { account in
                    SettingsDisclosure {
                        Label(account, systemImage: "person.crop.circle")
                    } content: {
                        ForEach(calendars.filter { $0.account == account }) { calendar in
                            Toggle(isOn: isShown(calendar)) {
                                Label {
                                    Text(calendar.title)
                                } icon: {
                                    Circle().fill(HexColor.color(calendar.colorHex)).frame(width: 10, height: 10)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func accounts(_ calendars: [CalendarInfo]) -> [String] {
        var seen = Set<String>()
        return calendars.map(\.account).filter { seen.insert($0).inserted }
    }

    private func isShown(_ calendar: CalendarInfo) -> Binding<Bool> {
        Binding(
            get: { !settings.hiddenCalendarIDs.contains(calendar.id) },
            set: { shown in
                settings.hiddenCalendarIDs.removeAll { $0 == calendar.id }
                if !shown { settings.hiddenCalendarIDs.append(calendar.id) }
            }
        )
    }
}

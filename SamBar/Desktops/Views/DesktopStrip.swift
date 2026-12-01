import SwiftData
import SwiftUI

/// The row of desktop pills for one screen.
struct DesktopStrip: View {
    let desktops: [Desktop]

    @Environment(DesktopSettings.self) private var settings
    @Environment(StyleSettings.self) private var style
    @Query private var groups: [DesktopGroup]

    var body: some View {
        let names = Dictionary(groups.map { ($0.desktopNumber, $0.name) }) { first, _ in first }
        HStack(alignment: .bottom, spacing: style.pillSpacing) {
            ForEach(visibleDesktops) { desktop in
                DesktopPill(desktop: desktop, name: names[desktop.number] ?? "")
            }
        }
    }

    private var visibleDesktops: [Desktop] {
        guard !settings.showsEmptyDesktops else { return desktops }
        return desktops.filter { $0.isActive || !$0.apps.isEmpty }
    }
}

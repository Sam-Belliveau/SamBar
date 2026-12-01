import SwiftData
import SwiftUI

/// Which apps belong on which desktop. Replaces the hand-edited `assign-desktops` script.
struct AssignmentsSettingsView: View {
    @Environment(DesktopsModel.self) private var desktops
    @Query(sort: \DesktopGroup.desktopNumber) private var groups: [DesktopGroup]

    var body: some View {
        Form {
            AssignmentSyncSection()
            ForEach(desktopNumbers, id: \.self) { number in
                DesktopGroupSection(number: number, group: groups.first { $0.desktopNumber == number })
            }
        }
    }

    /// Every existing desktop plus any with saved rules, then "All Desktops".
    private var desktopNumbers: [Int] {
        let live = desktops.snapshot.allDesktops.count
        let highest = max(live, groups.map(\.desktopNumber).max() ?? 0, 1)
        return Array(1...highest) + [DesktopGroup.allDesktops]
    }
}

import SwiftUI

/// The pages of the settings window, in sidebar order.
enum SettingsSection: String, CaseIterable, Identifiable, Hashable, Sendable {
    case application
    case desktops
    case calendar
    case style
    case assignments

    var id: Self { self }

    var title: String {
        switch self {
        case .application: "Application"
        case .desktops: "Desktops"
        case .calendar: "Calendar"
        case .style: "Style"
        case .assignments: "Desktop Assignments"
        }
    }

    var systemImage: String {
        switch self {
        case .application: "gearshape"
        case .desktops: "display"
        case .calendar: "calendar"
        case .style: "paintbrush"
        case .assignments: "square.grid.3x1.below.line.grid.1x2"
        }
    }

    /// Tile color in the sidebar, as in System Settings.
    var tint: Color {
        switch self {
        case .application: .gray
        case .desktops: .blue
        case .calendar: .red
        case .style: .purple
        case .assignments: .orange
        }
    }
}

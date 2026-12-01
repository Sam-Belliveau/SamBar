import OSLog

/// One logger per feature area, so Console.app can filter SamBar by category.
extension Logger {
    private static let subsystem = "com.samb.SamBar"

    static let app = Logger(subsystem: subsystem, category: "App")
    static let persistence = Logger(subsystem: subsystem, category: "Persistence")
    static let desktops = Logger(subsystem: subsystem, category: "Desktops")
    static let assignments = Logger(subsystem: subsystem, category: "Assignments")
    static let calendar = Logger(subsystem: subsystem, category: "Calendar")
    static let system = Logger(subsystem: subsystem, category: "System")
}

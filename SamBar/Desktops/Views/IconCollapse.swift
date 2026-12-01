/// How many app icons a desktop shows before collapsing the rest into "⋯".
enum IconCollapse {
    /// Shows everything when only one icon would be hidden, since the "⋯" would
    /// take that icon's place anyway.
    static func visibleCount(total: Int, limit: Int) -> Int {
        let limit = max(limit, 1)
        return total > limit + 1 ? limit : total
    }
}

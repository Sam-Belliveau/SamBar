import Testing
@testable import SamBar

@Suite("Collapsing app icons")
struct IconCollapseTests {
    @Test(
        "Shows the limit, then ⋯, but never hides just one icon",
        arguments: [(3, 4, 3), (5, 4, 5), (6, 4, 4), (12, 4, 4), (2, 0, 2)]
    )
    func visibleCount(total: Int, limit: Int, expected: Int) {
        #expect(IconCollapse.visibleCount(total: total, limit: limit) == expected)
    }
}

import Testing
@testable import SamBar

@Suite("Assignment resolution")
struct AssignmentResolverTests {
    private let resolver = AssignmentResolver(
        explicit: ["com.adobe.photoshop": 2],
        patterns: [
            .init(desktop: 7, source: #"^com\.adobe\."#),
            .init(desktop: 9, source: "^Steam$"),
        ]
    )

    @Test("Explicit rules beat patterns")
    func explicitWins() {
        #expect(resolver.desktop(forBundleID: "com.adobe.Photoshop", name: "Photoshop") == 2)
    }

    @Test("Patterns match bundle IDs case-insensitively")
    func patternOnBundleID() {
        #expect(resolver.desktop(forBundleID: "COM.ADOBE.Illustrator", name: "Illustrator") == 7)
    }

    @Test("Patterns also match app names")
    func patternOnName() {
        #expect(resolver.desktop(forBundleID: "com.valvesoftware.steam", name: "Steam") == 9)
    }

    @Test func unmatched() {
        #expect(resolver.desktop(forBundleID: "com.apple.Safari", name: "Safari") == nil)
    }

    @Test("Invalid patterns are ignored rather than matching everything")
    func invalidPattern() {
        let broken = AssignmentResolver(explicit: [:], patterns: [.init(desktop: 1, source: "(")])
        #expect(broken.desktop(forBundleID: "anything", name: "Anything") == nil)
    }
}

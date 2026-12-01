import Foundation
import Testing
@testable import SamBar

@Suite("SkyLight display parsing")
struct ManagedDisplayTests {
    @Test func parsesDisplayDictionary() throws {
        let raw: [String: Any] = [
            "Display Identifier": "ABC",
            "Current Space": ["ManagedSpaceID": NSNumber(value: 5)],
            "Spaces": [
                ["ManagedSpaceID": NSNumber(value: 1), "uuid": "", "type": 0],
                ["ManagedSpaceID": NSNumber(value: 5), "uuid": "X", "type": 4],
            ],
        ]
        let display = try #require(ManagedDisplay(dictionary: raw))
        #expect(display.identifier == "ABC")
        #expect(display.currentSpaceID == 5)
        #expect(display.spaces.map(\.kind) == [.desktop, .fullscreen])
    }

    @Test func rejectsIncompleteDictionary() {
        #expect(ManagedDisplay(dictionary: ["Display Identifier": "ABC"]) == nil)
    }
}

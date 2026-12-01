import SwiftUI
import Testing
@testable import SamBar

@Suite("Hex colors")
struct HexColorTests {
    @Test(arguments: ["#FF453AFF", "#00000080", "#C8C8C8F0"])
    func roundTrip(hex: String) {
        #expect(HexColor.hex(HexColor.nsColor(hex)) == hex)
    }

    @Test("Six digits means fully opaque")
    func impliedAlpha() {
        #expect(HexColor.hex(HexColor.nsColor("#336699")) == "#336699FF")
    }

    @Test("Garbage renders clear instead of crashing")
    func malformed() {
        #expect(HexColor.hex(HexColor.nsColor("not a color")) == "#00000000")
    }
}

@Suite("Font metrics")
struct FontSpecTests {
    @Test("Capitals sit slightly below the line box centre, so text is nudged up")
    func opticalOffset() {
        let offset = FontSpec(family: "", size: 14, weight: .bold).opticalCenterOffset
        #expect(offset > 0 && offset < 2)
    }
}

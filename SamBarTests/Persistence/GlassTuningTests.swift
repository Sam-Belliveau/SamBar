import Foundation
import Testing
@testable import SamBar

@Suite("Glass tuning")
struct GlassTuningTests {
    @Test(
        "Private keys read as words",
        arguments: [
            ("inputInnerRefractionAmount", "Inner Refraction Amount"),
            ("inputBlurOpacity0", "Blur Opacity 0"),
            ("inputSDRHoldingToneEnabled", "SDR Holding Tone Enabled"),
            ("inputKeyFillHighlightSpreadSDR", "Key Fill Highlight Spread SDR"),
            ("_subduedState", "Subdued State"),
        ]
    )
    func titles(key: String, title: String) {
        #expect(GlassNames.title(key) == title)
    }

    @Test("Overrides are kept per glass kind and survive encoding")
    func roundTrip() throws {
        var tuning = GlassTuning()
        tuning[.base, "glassBackground.inputBlurRadius"] = 12
        tuning[.edge, "@_inverseMeshed"] = 1
        tuning.setTint("#FF000033", for: .edge)
        tuning.edgeOpacity = 0.3
        let decoded = try JSONDecoder().decode(GlassTuning.self, from: JSONEncoder().encode(tuning))
        #expect(decoded == tuning)
        #expect(decoded.overrides(for: .base) == ["glassBackground.inputBlurRadius": 12])
        #expect(decoded[.edge, "glassBackground.inputBlurRadius"] == nil)
        #expect(!decoded.isEmpty)
    }

    @Test("Clearing every value leaves nothing set")
    func clearing() {
        var tuning = GlassTuning()
        tuning[.base, "glassBackground.inputBlurRadius"] = 12
        tuning[.base, "glassBackground.inputBlurRadius"] = nil
        #expect(tuning.overrides(for: .base).isEmpty)
        #expect(tuning.isEmpty)
    }
}

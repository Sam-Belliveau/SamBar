import Testing
@testable import SamBar

@Suite("Glass frost")
struct GlassTuningTests {
    @Test("Clear is AppKit's own glass")
    func clear() {
        #expect(GlassFrost.clear.tuning == GlassTuning())
    }

    @Test("Each step blurs more and tones what shows through more evenly")
    func ordering() {
        let steps = [GlassFrost.light, .medium, .heavy].map(\.tuning)
        for kind in GlassLayerKind.allCases {
            let blur = steps.map { $0[kind, "glassBackground.inputBlurRadius"] ?? 0 }
            let white = steps.map { $0[kind, "glassBackground.inputFaceColorMatrixWhite"] ?? 1 }
            #expect(blur == blur.sorted() && Set(blur).count == blur.count)
            #expect(white == white.sorted(by: >))
        }
    }

    @Test("Clearing every value leaves nothing set")
    func clearing() {
        var tuning = GlassTuning()
        tuning[.base, "glassBackground.inputBlurRadius"] = 12
        tuning[.base, "glassBackground.inputBlurRadius"] = nil
        #expect(tuning == GlassTuning())
    }
}

import Testing
@testable import SamBar

@Suite("Glass tone and blur")
struct GlassTuningTests {
    private let blur = "glassBackground.inputBlurRadius"

    @Test("Light glass with AppKit's blur is AppKit's glass")
    func appKit() {
        #expect(GlassTone.light.tuning(blur: GlassTone.appKitBlur) == GlassTuning())
    }

    @Test("Blur changes only the body's glass", arguments: GlassTone.allCases)
    func blurs(tone: GlassTone) {
        let tuning = tone.tuning(blur: 12)
        #expect(tuning[.base, blur] == 12)
        #expect(tuning.overrides(for: .rim).isEmpty)
        #expect(tuning.overrides(for: .clear).isEmpty)
    }

    @Test("Dark glass brings bright backgrounds down")
    func dark() {
        let tuning = GlassTone.dark.tuning(blur: GlassTone.appKitBlur)
        let white = tuning[.base, "glassBackground.inputFaceColorMatrixWhite"]
        #expect((white ?? 1) < 0.9)
    }

    @Test("Clearing every value leaves nothing set")
    func clearing() {
        var tuning = GlassTuning()
        tuning[.base, blur] = 12
        tuning[.base, blur] = nil
        #expect(tuning == GlassTuning())
    }
}

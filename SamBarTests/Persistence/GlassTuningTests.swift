import Testing
@testable import SamBar

@Suite("Glass frost")
struct GlassTuningTests {
    private let blur = "glassBackground.inputBlurRadius"

    @Test("Clear is AppKit's own glass")
    func clear() {
        #expect(GlassFrost.clear.tuning == GlassTuning())
    }

    @Test("Each step blurs more and tones what shows through more evenly")
    func ordering() {
        let steps = [GlassFrost.light, .medium, .heavy].map(\.tuning)
        for kind in [GlassLayerKind.base, .clear] {
            let blurs = steps.map { $0[kind, blur] ?? 0 }
            let whites = steps.map { $0[kind, "glassBackground.inputFaceColorMatrixWhite"] ?? 1 }
            #expect(blurs == blurs.sorted() && Set(blurs).count == blurs.count)
            #expect(whites == whites.sorted(by: >))
        }
    }

    @Test("Frost leaves the rim over Liquid Glass alone, at full strength", arguments: [
        GlassFrost.light, .medium, .heavy,
    ])
    func rim(frost: GlassFrost) {
        #expect(frost.tuning.overrides(for: .rim).isEmpty)
        #expect(frost.tuning.edgeOpacity == 1)
    }

    @Test("Clearing every value leaves nothing set")
    func clearing() {
        var tuning = GlassTuning()
        tuning[.base, blur] = 12
        tuning[.base, blur] = nil
        #expect(tuning == GlassTuning())
    }
}

import CoreGraphics
import Testing
@testable import SamBar

@Suite("Nearest pill target")
struct NearestTargetTests {
    private let row: [(String, CGRect)] = [
        ("label", CGRect(x: 0, y: 0, width: 20, height: 20)),
        ("mail", CGRect(x: 30, y: 2, width: 16, height: 16)),
        ("chat", CGRect(x: 56, y: 2, width: 16, height: 16)),
    ]

    @Test("Inside a target picks it")
    func inside() {
        #expect(NearestTarget.find(x: 40, among: row) == "mail")
    }

    @Test("The gap splits at its midpoint")
    func gapMidpoint() {
        #expect(NearestTarget.find(x: 24, among: row) == "label")
        #expect(NearestTarget.find(x: 26, among: row) == "mail")
        #expect(NearestTarget.find(x: 50, among: row) == "mail")
        #expect(NearestTarget.find(x: 52, among: row) == "chat")
    }

    @Test("Padding past the ends belongs to the end targets")
    func ends() {
        #expect(NearestTarget.find(x: -5, among: row) == "label")
        #expect(NearestTarget.find(x: 90, among: row) == "chat")
    }

    @Test func empty() {
        #expect(NearestTarget.find(x: 0, among: [(String, CGRect)]()) == nil)
    }
}

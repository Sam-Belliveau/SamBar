import Testing
@testable import SamBar

@Suite("Blue noise")
struct BlueNoiseTests {
    private let size = 32
    private var ranks: [Int] { BlueNoise.ranks(size: size) }

    @Test("Every threshold appears exactly once")
    func permutation() {
        #expect(ranks.sorted() == Array(0..<(size * size)))
    }

    @Test("The lowest ranks are spread out, never touching")
    func spreadOut() {
        let ranks = ranks
        let lowest = ranks.indices.filter { ranks[$0] < size * size / 16 }
        let touching = lowest.contains { first in
            lowest.contains { second in first != second && torusDistanceSquared(first, second) <= 2 }
        }
        #expect(!touching)
    }

    @Test("The texture is deterministic")
    func deterministic() {
        let first = BlueNoise.ranks(size: 16)
        let second = BlueNoise.ranks(size: 16)
        #expect(first == second)
    }

    private func torusDistanceSquared(_ first: Int, _ second: Int) -> Int {
        let dx = abs(first % size - second % size)
        let dy = abs(first / size - second / size)
        let wrappedX = min(dx, size - dx)
        let wrappedY = min(dy, size - dy)
        return wrappedX * wrappedX + wrappedY * wrappedY
    }
}

import CoreGraphics
import Foundation

/// A tileable blue-noise threshold map, made with Ulichney's void-and-cluster
/// method. Every value 0..<size² appears once, and values that are close in
/// rank are spread as far apart as possible, so using it to offset blur samples
/// turns banding into fine, even grain with no visible clumps.
enum BlueNoise {
    /// The 64×64 texture the glass shader samples, generated once.
    static let texture: CGImage? = image(size: 64)

    static func image(size: Int) -> CGImage? {
        let ranks = ranks(size: size)
        let count = size * size
        let pixels = ranks.map { UInt8(($0 * 256) / count) }
        guard let provider = CGDataProvider(data: Data(pixels) as CFData) else { return nil }
        // `decode:` is an unsafe pointer parameter; passing nil uses the default mapping.
        return unsafe CGImage(
            width: size,
            height: size,
            bitsPerComponent: 8,
            bitsPerPixel: 8,
            bytesPerRow: size,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        )
    }

    /// The rank (0..<size²) of every pixel, row by row.
    static func ranks(size: Int) -> [Int] {
        let field = EnergyField(size: size)
        let count = size * size
        let initial = relaxed(field.seedPattern(fraction: 0.1))
        var rank = Array(repeating: 0, count: count)

        // Phase 1: remove the tightest clusters of the initial pattern, ranking downward.
        var pattern = initial
        var energy = field.energy(of: pattern)
        var ones = pattern.count { $0 }
        while ones > 0 {
            let cluster = field.extreme(energy, where: pattern, value: true, largest: true)
            field.set(&pattern, &energy, cluster, to: false)
            ones -= 1
            rank[cluster] = ones
        }

        // Phase 2: fill the largest voids up to half the pixels, ranking upward.
        pattern = initial
        energy = field.energy(of: pattern)
        var next = initial.count { $0 }
        while next < count / 2 {
            let void = field.extreme(energy, where: pattern, value: false, largest: false)
            field.set(&pattern, &energy, void, to: true)
            rank[void] = next
            next += 1
        }

        // Phase 3: the empty pixels are now the minority; fill their tightest clusters.
        var empty = pattern.map { !$0 }
        energy = field.energy(of: empty)
        while next < count {
            let cluster = field.extreme(energy, where: empty, value: true, largest: true)
            field.set(&empty, &energy, cluster, to: false)
            rank[cluster] = next
            next += 1
        }
        return rank
    }

    /// Swaps the tightest cluster into the largest void until that stops
    /// changing anything, giving an evenly spread starting pattern.
    private static func relaxed(_ seed: ([Bool], EnergyField)) -> [Bool] {
        var (pattern, field) = seed
        var energy = field.energy(of: pattern)
        while true {
            let cluster = field.extreme(energy, where: pattern, value: true, largest: true)
            field.set(&pattern, &energy, cluster, to: false)
            let void = field.extreme(energy, where: pattern, value: false, largest: false)
            field.set(&pattern, &energy, void, to: true)
            if void == cluster { return pattern }
        }
    }
}

/// Gaussian "energy" on a torus: high where set pixels crowd together, low in gaps.
private struct EnergyField {
    let size: Int
    /// Offsets within three sigma and their weights; beyond that the energy is negligible.
    private let kernel: [(dx: Int, dy: Int, weight: Double)]

    init(size: Int, sigma: Double = 1.5) {
        self.size = size
        let reach = Int((sigma * 3).rounded(.up))
        var kernel: [(Int, Int, Double)] = []
        for dy in -reach...reach {
            for dx in -reach...reach {
                kernel.append((dx, dy, exp(-Double(dx * dx + dy * dy) / (2 * sigma * sigma))))
            }
        }
        self.kernel = kernel
    }

    /// A deterministic random pattern with about `fraction` of the pixels set.
    func seedPattern(fraction: Double) -> ([Bool], Self) {
        var generator = SplitMix64(seed: 0x5A3B_A2C0_FFEE)
        let pattern = (0..<(size * size)).map { _ in Double(generator.next() % 10_000) / 10_000 < fraction }
        return (pattern, self)
    }

    func energy(of pattern: [Bool]) -> [Double] {
        var energy = Array(repeating: 0.0, count: size * size)
        for index in pattern.indices where pattern[index] {
            spread(&energy, from: index, sign: 1)
        }
        return energy
    }

    func set(_ pattern: inout [Bool], _ energy: inout [Double], _ index: Int, to value: Bool) {
        guard pattern[index] != value else { return }
        pattern[index] = value
        spread(&energy, from: index, sign: value ? 1 : -1)
    }

    /// The pixel with the highest (or lowest) energy among those whose pattern value is `value`.
    func extreme(_ energy: [Double], where pattern: [Bool], value: Bool, largest: Bool) -> Int {
        var best = -1
        for index in energy.indices where pattern[index] == value {
            if best < 0 || (largest ? energy[index] > energy[best] : energy[index] < energy[best]) {
                best = index
            }
        }
        return best
    }

    private func spread(_ energy: inout [Double], from index: Int, sign: Double) {
        let x = index % size
        let y = index / size
        for (dx, dy, weight) in kernel {
            let column = (x + dx + size) % size
            let row = (y + dy + size) % size
            energy[row * size + column] += sign * weight
        }
    }
}

/// A tiny, fast, seedable generator so the texture is identical on every launch.
private struct SplitMix64 {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return value ^ (value >> 31)
    }
}

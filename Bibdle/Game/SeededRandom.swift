import Foundation

/// SplitMix64: a tiny, well-known seeded generator. Same seed -> same sequence on every
/// device and Swift version (unlike SystemRandomNumberGenerator or Hasher).
struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

extension Array {
    /// Fisher–Yates shuffle written out by hand, because the standard library's
    /// `shuffled(using:)` algorithm is not guaranteed to stay the same across Swift versions.
    func stableShuffled(seed: UInt64) -> [Element] {
        var result = self
        guard result.count > 1 else { return result }
        var rng = SplitMix64(seed: seed)
        for i in stride(from: result.count - 1, to: 0, by: -1) {
            let j = Int(rng.next() % UInt64(i + 1))
            result.swapAt(i, j)
        }
        return result
    }
}

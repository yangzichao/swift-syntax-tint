struct SeededGenerator: RandomNumberGenerator {
    private static let goldenGamma: UInt64 = 0x9E37_79B9_7F4A_7C15
    private static let firstMixMultiplier: UInt64 = 0xBF58_476D_1CE4_E5B9
    private static let secondMixMultiplier: UInt64 = 0x94D0_49BB_1331_11EB

    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    mutating func next() -> UInt64 {
        state &+= Self.goldenGamma
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* Self.firstMixMultiplier
        mixed = (mixed ^ (mixed >> 27)) &* Self.secondMixMultiplier
        return mixed ^ (mixed >> 31)
    }
}

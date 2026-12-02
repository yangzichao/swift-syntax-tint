import Foundation
import Testing

struct PropertyCheck {
    private static let defaultSeed: UInt64 = 20_261_202
    private static let fnvOffsetBasis: UInt64 = 0xcbf2_9ce4_8422_2325
    private static let fnvPrime: UInt64 = 0x0000_0100_0000_01b3

    static let baseSeed = ProcessInfo.processInfo.environment["SYNTAX_TINT_SEED"].flatMap { UInt64($0) } ?? defaultSeed
    static let iterationScale = environmentNumber("SYNTAX_TINT_PROPERTY_SCALE") ?? 1

    let name: String
    let iterations: Int
    var shrinksWithinPieces = true

    func check(
        generate: (inout SeededGenerator) -> [String],
        problem: ([String]) -> String?,
        sourceLocation: SourceLocation = #_sourceLocation
    ) {
        var generator = SeededGenerator(seed: Self.baseSeed ^ Self.stableHash(name))
        for _ in 0..<iterations * Self.iterationScale {
            let pieces = generate(&generator)
            guard problem(pieces) != nil else { continue }
            let smallest = PieceShrinker(shrinksWithinPieces: shrinksWithinPieces).shrink(pieces) { problem($0) != nil }
            let description = problem(smallest) ?? "the problem went away while shrinking"
            Issue.record(
                "\(name): \(description), for \(smallest.joined().debugDescription). Rerun with SYNTAX_TINT_SEED=\(Self.baseSeed).",
                sourceLocation: sourceLocation)
            return
        }
    }

    private static func environmentNumber(_ name: String) -> Int? {
        ProcessInfo.processInfo.environment[name].flatMap { Int($0) }
    }

    private static func stableHash(_ text: String) -> UInt64 {
        text.utf8.reduce(fnvOffsetBasis) { ($0 ^ UInt64($1)) &* fnvPrime }
    }
}

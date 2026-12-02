struct InputMutator {
    private enum Mutation: CaseIterable {
        case insertPiece
        case removeSpan
        case duplicateSpan
        case replaceScalar
        case spliceFromCorpus
        case repeatSpan
    }

    private static let interestingScalars: [Unicode.Scalar] = Array(
        " \t\n\r\u{0C}\u{0}!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~aZ09é\u{301}\u{FEFF}\u{2028}😀".unicodeScalars)
    private static let longestEdit = 64
    private static let mutationsPerInput = 1...4
    private static let repetitions = 2...32

    let corpus: [[Unicode.Scalar]]
    let longestInput: Int

    func mutated(_ input: [Unicode.Scalar], using generator: inout SeededGenerator) -> [Unicode.Scalar] {
        var scalars = input
        for _ in 0..<Int.random(in: Self.mutationsPerInput, using: &generator) {
            mutate(&scalars, using: &generator)
        }
        return Array(scalars.prefix(longestInput))
    }

    private func mutate(_ scalars: inout [Unicode.Scalar], using generator: inout SeededGenerator) {
        let position = Int.random(in: 0...scalars.count, using: &generator)
        let span = randomSpan(from: position, in: scalars, using: &generator)
        switch Mutation.allCases.randomElement(using: &generator) ?? .insertPiece {
        case .insertPiece:
            let piece = RandomPieces.vocabulary.randomElement(using: &generator) ?? ""
            scalars.insert(contentsOf: piece.unicodeScalars, at: position)
        case .removeSpan:
            scalars.removeSubrange(span)
        case .duplicateSpan:
            scalars.insert(contentsOf: scalars[span], at: Int.random(in: 0...scalars.count, using: &generator))
        case .replaceScalar:
            guard position < scalars.count, let scalar = Self.interestingScalars.randomElement(using: &generator) else { return }
            scalars[position] = scalar
        case .spliceFromCorpus:
            let donor = corpus.randomElement(using: &generator) ?? []
            let donorStart = Int.random(in: 0...donor.count, using: &generator)
            scalars.insert(contentsOf: donor[randomSpan(from: donorStart, in: donor, using: &generator)], at: position)
        case .repeatSpan:
            let repeated = Array(scalars[span])
            for _ in 0..<Int.random(in: Self.repetitions, using: &generator) {
                scalars.insert(contentsOf: repeated, at: position)
            }
        }
    }

    private func randomSpan(from start: Int, in scalars: [Unicode.Scalar], using generator: inout SeededGenerator) -> Range<Int> {
        start..<min(start + Int.random(in: 0...Self.longestEdit, using: &generator), scalars.count)
    }
}

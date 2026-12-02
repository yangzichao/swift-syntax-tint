import SyntaxTint
import Testing

struct MutationalFuzzTests {
    private static let corpus =
        LanguageSample.all.map { Array($0.source.unicodeScalars) } + RandomPieces.vocabulary.map { Array($0.unicodeScalars) }
    private static let keptInputsLimit = 256

    @Test(arguments: SyntaxLanguage.all)
    func mutatedInputsKeepTheirShapeLineEndingsAndSpeed(language: SyntaxLanguage) throws {
        let sample = try #require(LanguageSample.all.first { $0.language == language })
        let timing = ScanTiming(calibratingWith: sample.source, language: language)
        let mutator = InputMutator(corpus: Self.corpus, longestInput: FuzzSettings.longestInput)
        var generator = SeededGenerator(seed: PropertyCheck.baseSeed ^ UInt64(language.id.utf16.count) << 32)
        var pool = Self.corpus
        let deadline = FuzzSettings.secondsPerLanguage.map { ContinuousClock.now + .seconds($0) }
        var inputCount = 0
        while deadline.map({ ContinuousClock.now < $0 }) ?? (inputCount < FuzzSettings.inputsPerLanguageByDefault) {
            inputCount += 1
            let scalars = mutator.mutated(pool.randomElement(using: &generator) ?? [], using: &generator)
            let text = String(String.UnicodeScalarView(scalars))
            if let problem = Self.problem(in: text, language: language, timing: timing) {
                Issue.record(
                    "\(language.id): \(problem), for \(text.debugDescription). Rerun with SYNTAX_TINT_SEED=\(PropertyCheck.baseSeed).")
                return
            }
            if pool.count < Self.keptInputsLimit + Self.corpus.count, Int.random(in: 0..<8, using: &generator) == 0 {
                pool.append(scalars)
            }
        }
    }

    private static func problem(in text: String, language: SyntaxLanguage, timing: ScanTiming) -> String? {
        if let problem = shrunkProblem(in: text, { TokenShape.problem(in: $0, language: language) }) { return problem }
        if !text.unicodeScalars.contains("\r"),
            let problem = shrunkProblem(in: text, { LineEndings.problem(in: $0, language: language) })
        {
            return problem
        }
        return timing.slowScanProblem(in: text, language: language)
    }

    private static func shrunkProblem(in text: String, _ problem: (String) -> String?) -> String? {
        guard problem(text) != nil else { return nil }
        let smallest = PieceShrinker(shrinksWithinPieces: false).shrink(text.map(String.init)) { candidate in
            problem(candidate.joined()) != nil
        }
        let smallestText = smallest.joined()
        return "\(problem(smallestText) ?? "a problem") (shrunk to \(smallestText.debugDescription))"
    }
}

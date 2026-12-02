import SyntaxTint
import Testing

struct RepeatedPieceGrowthTests {
    private static let piecesPerLanguageByDefault = 12

    @Test(arguments: SyntaxLanguage.all)
    func aPieceRepeatedManyTimesScansInLinearTime(language: SyntaxLanguage) throws {
        let sample = try #require(LanguageSample.all.first { $0.language == language })
        let timing = ScanTiming(calibratingWith: sample.source, language: language)
        var generator = SeededGenerator(seed: PropertyCheck.baseSeed ^ UInt64(language.id.utf16.count))
        let pieces =
            FuzzSettings.secondsPerLanguage == nil
            ? Array(RandomPieces.vocabulary.shuffled(using: &generator).prefix(Self.piecesPerLanguageByDefault))
            : RandomPieces.vocabulary
        for piece in pieces {
            let text = String(repeating: piece, count: FuzzSettings.longestInput / piece.utf16.count)
            if let problem = timing.slowScanProblem(in: text, language: language) {
                Issue.record("\(language.id): \(problem), for \(piece.debugDescription) repeated")
            }
        }
    }
}

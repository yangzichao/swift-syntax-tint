import SyntaxTint
import Testing

struct LineEndingProperties {
    @Test(arguments: SyntaxLanguage.all)
    func windowsLineEndingsColorTheSameText(language: SyntaxLanguage) {
        PropertyCheck(name: "line endings in \(language.id)", iterations: 300).check { generator in
            RandomPieces.pieces(from: RandomPieces.vocabularyWithoutCarriageReturns, using: &generator)
        } problem: { pieces in
            LineEndings.problem(in: pieces.joined(), language: language)
        }
    }

    @Test(arguments: LanguageSample.all)
    func samplesColorTheSameWithWindowsLineEndings(sample: LanguageSample) {
        #expect(LineEndings.problem(in: sample.source, language: sample.language) == nil)
    }
}

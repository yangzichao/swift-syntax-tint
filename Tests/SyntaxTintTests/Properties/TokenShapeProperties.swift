import SyntaxTint
import Testing

struct TokenShapeProperties {
    @Test(arguments: SyntaxLanguage.all)
    func tokensAreOrderedNonEmptyInBoundsAndWholeCharacters(language: SyntaxLanguage) {
        PropertyCheck(name: "token shape in \(language.id)", iterations: 400).check { generator in
            RandomPieces.pieces(using: &generator)
        } problem: { pieces in
            TokenShape.problem(in: pieces.joined(), language: language)
        }
    }

    @Test(arguments: SyntaxLanguage.all)
    func emptyTextHasNoTokens(language: SyntaxLanguage) {
        #expect(language.tokens(in: "").isEmpty)
    }
}

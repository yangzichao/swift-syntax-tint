import Testing

@testable import SyntaxTint

struct FragmentCompositionProperties {
    static let codeLanguages = SyntaxLanguage.all.filter { language in
        if case .code = language.grammar { true } else { false }
    }

    @Test(arguments: codeLanguages)
    func commentsStringsAndNumbersKeepTheirColorsInAnyOrder(language: SyntaxLanguage) throws {
        guard case .code(let grammar) = language.grammar else { throw LanguageIsNotCode() }
        let fragments = CodeFragment.fragments(of: grammar)
        let fragmentsByText = Dictionary(fragments.map { ($0.text, $0) }) { first, _ in first }
        let vocabulary = fragments.map(\.text) + ComposedCode.separators
        var check = PropertyCheck(name: "fragments in \(language.id)", iterations: 300)
        check.shrinksWithinPieces = false
        check.check { generator in
            RandomPieces.pieces(from: vocabulary, maximumCount: 16, using: &generator)
        } problem: { pieces in
            let code = ComposedCode(pieces: pieces, fragmentsByText: fragmentsByText)
            let actual = language.tokens(in: code.text)
            guard actual != code.expectedTokens else { return nil }
            return "colored \(coloredText(code.text, as: language)), expected \(code.expectedTokens.map(\.kind))"
        }
    }

    private struct LanguageIsNotCode: Error {}
}

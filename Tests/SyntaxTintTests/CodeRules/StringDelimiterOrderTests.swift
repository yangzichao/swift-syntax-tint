import Foundation
import Testing

@testable import SyntaxTint

struct StringDelimiterOrderTests {
    @Test func delimiterThatNeedsAPrefixWinsOverAPlainOneOfTheSameLength() {
        let grammar = CodeGrammar(
            strings: [
                StringDelimiter("\"", spansLines: true),
                StringDelimiter("\"", escape: nil, spansLines: true, opening: .onlyAfterPrefix(["r"])),
            ],
            stringPrefixes: ["r"])
        #expect(coloredText(#"r"a\" x"#, grammar: grammar) == [#"string r"a\""#])
    }

    @Test func longerDelimiterWinsOverAShorterOne() {
        let grammar = CodeGrammar(strings: [StringDelimiter("\""), StringDelimiter("\"\"\"", spansLines: true)])
        #expect(coloredText("\"\"\"a\nb\"\"\"", grammar: grammar) == ["string \"\"\"a\nb\"\"\""])
    }

    private func coloredText(_ text: String, grammar: CodeGrammar) -> [String] {
        let units = Array(text.utf16)
        return CodeScanner.tokens(in: SourceText(units: units), grammar: grammar).map { token in
            let tokenUnits = units[token.range.location..<NSMaxRange(token.range)]
            return "\(token.kind.rawValue) \(String(decoding: tokenUnits, as: UTF16.self))"
        }
    }
}

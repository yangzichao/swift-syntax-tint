import Foundation
import SyntaxTint
import Testing

struct TokenInvariantTests {
    private static let pieces = [
        "a", "Z", "_", "9", "0x", ".", "..", " ", "\t", "\n", "\r\n", "\"", "'", "`", "\"\"\"", "'''", "#", "#!", "//", "/*",
        "*/", "--", "--[[", "]]", "<", ">", "</", "/>", "<!--", "-->", "<script>", "</script>", "<style>", "{", "}", "#{", "${",
        "$(", ")", "(", "[", "]", "#[", "@", "@@", "$", "\\", ":", "::", "=", "==", "!", "!!", "&", "*", "|", ">-", "-", "+",
        ";", ",", "%", "?", "é", "😀", "\u{FEFF}", "func", "def", "class", "let", "import", "url(", "@media", "!important",
        "r#\"", "\"#", "R\"(", ")\"", "f\"", "=begin", "=end", "&amp;", "<![CDATA[", "<?", "?>", "- ", "key: ", "run: |",
    ]

    @Test(arguments: SyntaxLanguage.all)
    func tokensAreOrderedNonEmptyInBoundsAndWholeCharacters(language: SyntaxLanguage) {
        var generator = SeededGenerator(seed: UInt64(truncatingIfNeeded: language.id.utf8.reduce(5_381) { $0 &* 33 &+ Int($1) }))
        for _ in 0..<400 {
            let pieceCount = Int.random(in: 0...60, using: &generator)
            let text = (0..<pieceCount).map { _ in Self.pieces.randomElement(using: &generator) ?? "" }.joined()
            let units = Array(text.utf16)
            var previousEnd = 0
            for token in language.tokens(in: text) {
                let start = token.range.location
                let end = start + token.range.length
                #expect(token.range.length > 0, "\(language.id) \(text.debugDescription)")
                #expect(start >= previousEnd, "\(language.id) \(text.debugDescription)")
                #expect(end <= units.count, "\(language.id) \(text.debugDescription)")
                if start < units.count { #expect(!UTF16.isTrailSurrogate(units[start]), "\(language.id) \(text.debugDescription)") }
                if end > 0, end <= units.count {
                    #expect(!UTF16.isLeadSurrogate(units[end - 1]), "\(language.id) \(text.debugDescription)")
                }
                previousEnd = end
            }
        }
    }

    @Test(arguments: SyntaxLanguage.all)
    func emptyTextHasNoTokens(language: SyntaxLanguage) {
        #expect(language.tokens(in: "").isEmpty)
    }
}

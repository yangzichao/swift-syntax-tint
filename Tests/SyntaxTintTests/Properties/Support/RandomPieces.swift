enum RandomPieces {
    static let vocabulary = [
        "a", "Z", "_", "9", "0x", "1e", "e+", ".5", "1_000", ".", "..", " ", "  ", "\t", "\n", "\r\n", "\r", "\u{0C}", "\u{0}",
        "\"", "'", "`", "\"\"\"", "'''", "#", "#!", "//", "/*", "*/", "--", "--[[", "]]", "[[", "<", ">", "</", "/>", "<!--", "-->",
        "<!", "<script>", "</script>", "<style>", "</style>", "<script lang=\"ts\">", "{", "}", "#{", "${", "{{", "}}", "$(", ")",
        "(", "[", "]", "#[", "@", "@@", "$", "$'", "@\"", "$@\"", "\\", ":", "::", "=", "==", "!", "!=", "!!", "&", "&amp;", "*",
        "|", "||", ">-", "-", "+", ";", ",", "%", "?", "é", "e\u{301}", "😀", "👨‍👩‍👧", "\u{FEFF}", "\u{2028}", "func", "def",
        "class", "let", "fn", "end", "then", "import", "export", "SELECT", "ONBUILD", "RUN", "url(", "@media", "!important",
        "r#\"", "\"#", "R\"(", ")\"", "f\"", "=begin", "=end", "<![CDATA[", "<?", "?>", "- ", "key: ", "run: |", "[section]",
        "all: deps", "MAX_SIZE", "Type", "name(",
    ]
    static let vocabularyWithoutCarriageReturns = vocabulary.filter { !$0.unicodeScalars.contains("\r") }

    static func pieces(from vocabulary: [String] = vocabulary, maximumCount: Int = 60, using generator: inout SeededGenerator)
        -> [String]
    {
        let count = Int.random(in: 0...maximumCount, using: &generator)
        return (0..<count).compactMap { _ in vocabulary.randomElement(using: &generator) }
    }
}

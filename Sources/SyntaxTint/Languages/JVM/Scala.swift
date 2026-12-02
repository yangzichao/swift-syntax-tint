extension SyntaxLanguage {
    /// Scala, from `.scala` files and sbt builds.
    public static let scala = SyntaxLanguage(
        id: "scala", name: "Scala", fileExtensions: ["scala", "sc", "sbt"], codeBlockNames: ["scala", "sbt"],
        grammar: .code(.scala))
}

extension CodeGrammar {
    static let scala = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.nestingSlashStar],
        strings: [StringDelimiter("\"\"\"", escape: nil, spansLines: true), .doubleQuoted, .characterLiteral],
        stringPrefixes: ["s", "f", "raw"],
        words: WordTable(
            functionNamers: ["def"],
            typeNamers: ["class", "trait", "object", "type", "enum"],
            keywords: [
                "abstract", "case", "catch", "derives", "do", "else", "end", "export", "extends", "extension", "final",
                "finally", "for", "forSome", "given", "if", "implicit", "import", "inline", "lazy", "match", "new", "opaque",
                "open", "override", "package", "private", "protected", "return", "sealed", "then", "throw", "transparent",
                "try", "using", "val", "var", "while", "with", "yield",
            ],
            literals: ["true", "false", "null", "this", "super"]),
        attributeMarkers: [.word("@", allowsDots: true)],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)
}

extension SyntaxLanguage {
    /// Kotlin, from `.kt` files and `.kts` scripts.
    public static let kotlin = SyntaxLanguage(
        id: "kotlin", name: "Kotlin", fileExtensions: ["kt", "kts"], codeBlockNames: ["kotlin", "kt", "kts"],
        grammar: .code(.kotlin))
}

extension CodeGrammar {
    static let kotlin = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.nestingSlashStar],
        strings: [StringDelimiter("\"\"\"", escape: nil, spansLines: true), .doubleQuoted, .characterLiteral],
        words: WordTable(
            functionNamers: ["fun"],
            typeNamers: ["class", "interface", "object", "typealias"],
            keywords: [
                "abstract", "actual", "annotation", "as", "break", "by", "catch", "companion", "const", "constructor",
                "continue", "crossinline", "data", "do", "else", "enum", "expect", "external", "final", "finally", "for", "get",
                "if", "import", "in", "infix", "init", "inline", "inner", "internal", "is", "lateinit", "noinline", "open",
                "operator", "out", "override", "package", "private", "protected", "public", "reified", "return", "sealed",
                "set", "suspend", "tailrec", "throw", "try", "val", "value", "var", "vararg", "when", "where", "while",
            ],
            literals: ["true", "false", "null", "this", "super", "it"]),
        attributeMarkers: [.word("@", allowsDots: true)],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)
}

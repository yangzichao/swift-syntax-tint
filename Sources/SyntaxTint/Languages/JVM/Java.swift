extension SyntaxLanguage {
    /// Java, from `.java` files.
    public static let java = SyntaxLanguage(
        id: "java", name: "Java", fileExtensions: ["java", "jav"], codeBlockNames: ["java"], grammar: .code(.java))
}

extension CodeGrammar {
    static let java = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [.tripleDoubleQuoted, .doubleQuoted, .characterLiteral],
        words: WordTable(
            typeNamers: ["class", "interface", "enum", "record"],
            keywords: [
                "abstract", "assert", "break", "case", "catch", "const", "continue", "default", "do", "else", "exports",
                "extends", "final", "finally", "for", "goto", "if", "implements", "import", "instanceof", "module", "native",
                "new", "non-sealed", "open", "opens", "package", "permits", "private", "protected", "provides", "public",
                "requires", "return", "sealed", "static", "strictfp", "switch", "synchronized", "throw", "throws", "to",
                "transient", "transitive", "try", "uses", "var", "volatile", "when", "while", "with", "yield",
            ],
            literals: ["true", "false", "null", "this", "super"],
            types: ["boolean", "byte", "char", "double", "float", "int", "long", "short", "void"]),
        attributeMarkers: [.word("@", allowsDots: true)],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)
}

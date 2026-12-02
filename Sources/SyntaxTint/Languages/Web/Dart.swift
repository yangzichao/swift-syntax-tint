extension SyntaxLanguage {
    /// Dart, from `.dart` files.
    public static let dart = SyntaxLanguage(
        id: "dart", name: "Dart", fileExtensions: ["dart"], codeBlockNames: ["dart"], interpreters: ["dart"],
        grammar: .code(.dart))
}

extension CodeGrammar {
    static let dart = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.nestingSlashStar],
        strings: [.tripleDoubleQuoted, .tripleSingleQuoted, .doubleQuoted, .singleQuoted],
        stringPrefixes: ["r"],
        words: WordTable(
            typeNamers: ["class", "enum", "mixin", "extension", "typedef"],
            keywords: [
                "abstract", "as", "assert", "async", "await", "base", "break", "case", "catch", "const", "continue",
                "covariant", "default", "deferred", "do", "dynamic", "else", "export", "extends", "external", "factory",
                "final", "finally", "for", "get", "hide", "if", "implements", "import", "in", "interface", "is", "late",
                "library", "on", "operator", "part", "required", "rethrow", "return", "sealed", "set", "show", "static",
                "switch", "sync", "throw", "try", "var", "void", "when", "while", "with", "yield",
            ],
            literals: ["true", "false", "null", "this", "super"],
            types: ["bool", "double", "int", "num"]),
        attributeMarkers: [.word("@", allowsDots: true)],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)
}

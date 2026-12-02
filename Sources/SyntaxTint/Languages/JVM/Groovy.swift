extension SyntaxLanguage {
    /// Groovy, from `.groovy` files, Gradle builds, and a `Jenkinsfile`.
    public static let groovy = SyntaxLanguage(
        id: "groovy", name: "Groovy", fileExtensions: ["groovy", "gradle", "gvy"], fileNames: ["Jenkinsfile"],
        codeBlockNames: ["groovy", "gradle"], interpreters: ["groovy"], grammar: .code(.groovy))
}

extension CodeGrammar {
    static let groovy = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [.tripleDoubleQuoted, .tripleSingleQuoted, .doubleQuoted, .singleQuoted],
        words: WordTable(
            functionNamers: ["def"],
            typeNamers: ["class", "interface", "enum", "trait", "record"],
            keywords: [
                "abstract", "as", "assert", "break", "case", "catch", "continue", "default", "do", "else", "extends", "final",
                "finally", "for", "if", "implements", "import", "in", "instanceof", "new", "package", "private", "protected",
                "public", "return", "static", "switch", "synchronized", "throw", "throws", "try", "var", "while",
            ],
            literals: ["true", "false", "null", "this", "super", "it"],
            types: ["boolean", "byte", "char", "double", "float", "int", "long", "short", "void"]),
        attributeMarkers: [.word("@", allowsDots: true)],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)
}

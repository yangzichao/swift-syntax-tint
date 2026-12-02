extension SyntaxLanguage {
    /// JavaScript, from files such as `.js`, `.jsx`, and `.mjs`, and Node scripts.
    public static let javaScript = SyntaxLanguage(
        id: "javascript", name: "JavaScript", fileExtensions: ["js", "jsx", "mjs", "cjs"],
        codeBlockNames: ["javascript", "js", "jsx", "mjs", "cjs", "node"], interpreters: ["node", "nodejs"],
        grammar: .code(.javaScript))
}

extension CodeGrammar {
    static let javaScript = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [.doubleQuoted, .singleQuoted, StringDelimiter("`", spansLines: true)],
        words: WordTable(
            functionNamers: ["function"],
            typeNamers: ["class"],
            keywords: javaScriptKeywords,
            literals: javaScriptLiterals),
        attributeMarkers: [.word("@", allowsDots: true)],
        extraUnitsAnywhereInWord: [.dollarSign],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)

    static let javaScriptKeywords = [
        "as", "async", "await", "break", "case", "catch", "const", "continue", "debugger", "default", "delete", "do", "else",
        "export", "extends", "finally", "for", "from", "get", "if", "import", "in", "instanceof", "let", "new", "of", "return",
        "set", "static", "switch", "throw", "try", "typeof", "var", "void", "while", "with", "yield",
    ]

    static let javaScriptLiterals = ["true", "false", "null", "undefined", "this", "super", "NaN", "Infinity"]
}

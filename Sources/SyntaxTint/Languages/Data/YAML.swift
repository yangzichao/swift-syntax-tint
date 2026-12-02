extension SyntaxLanguage {
    /// YAML, from `.yaml` and `.yml` files.
    public static let yaml = SyntaxLanguage(
        id: "yaml", name: "YAML", fileExtensions: ["yaml", "yml"], fileNames: [".clang-format", ".clang-tidy", ".gemrc"],
        codeBlockNames: ["yaml", "yml"], grammar: .code(.yaml))
}

extension CodeGrammar {
    static let yaml = CodeGrammar(
        lineComments: [.numberSignAfterSpace],
        strings: [StringDelimiter("\"", spansLines: true), StringDelimiter("'", escape: nil, spansLines: true)],
        words: WordTable(literals: ["true", "false", "null", "yes", "no", "on", "off"], ignoresCase: true),
        attributeMarkers: [.word("!!"), .word("!")],
        variableMarkers: [.word("&"), .word("*")],
        wordsBeforeParenthesisAreFunctions: false,
        quotedStringsBeforeColonAreKeys: true,
        numbersAreWholeScalars: true,
        lineLeadingKeys: .beforeColon)
}

extension SyntaxLanguage {
    /// TOML, from `.toml` files and lock files such as `Cargo.lock`.
    public static let toml = SyntaxLanguage(
        id: "toml", name: "TOML", fileExtensions: ["toml"], fileNames: ["Cargo.lock", "Pipfile", "poetry.lock", "uv.lock"],
        codeBlockNames: ["toml"], grammar: .code(.toml))
}

extension CodeGrammar {
    static let toml = CodeGrammar(
        lineComments: [.numberSign],
        strings: [
            .tripleDoubleQuoted,
            StringDelimiter("'''", escape: nil, spansLines: true),
            .doubleQuoted,
            StringDelimiter("'", escape: nil),
        ],
        words: WordTable(literals: ["true", "false", "inf", "nan"]),
        wordsBeforeParenthesisAreFunctions: false,
        wordsBeforeEqualsAreKeys: true,
        numbersAreWholeScalars: true,
        lineLeadingKeys: .beforeEquals(allowsSpaces: true, leadingKeyword: nil),
        lineLeadingSectionsAreTypes: true)
}

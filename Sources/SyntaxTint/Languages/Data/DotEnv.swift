extension SyntaxLanguage {
    /// Environment files, such as `.env`, `.env.local`, and `.envrc`.
    public static let dotEnv = SyntaxLanguage(
        id: "dotenv", name: "dotenv", fileExtensions: ["env"], fileNames: [".env", ".envrc"], fileNamePrefixes: [".env."],
        codeBlockNames: ["dotenv", "env"], grammar: .code(.dotEnv))
}

extension CodeGrammar {
    static let dotEnv = CodeGrammar(
        lineComments: [.numberSignAfterSpace],
        strings: [StringDelimiter("\"", spansLines: true), StringDelimiter("'", escape: nil, spansLines: true)],
        variableMarkers: [.braced("${", close: "}"), .word("$")],
        wordsBeforeParenthesisAreFunctions: false,
        numbersAreWholeScalars: true,
        lineLeadingKeys: .beforeEquals(allowsSpaces: false, leadingKeyword: "export"))
}

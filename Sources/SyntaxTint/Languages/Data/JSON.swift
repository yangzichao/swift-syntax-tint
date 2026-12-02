extension SyntaxLanguage {
    public static let json = SyntaxLanguage(
        id: "json", name: "JSON",
        fileExtensions: ["json", "jsonc", "json5", "jsonl", "ndjson", "geojson", "webmanifest", "har", "ipynb", "xcstrings"],
        fileNames: ["Package.resolved", ".babelrc", ".eslintrc", ".prettierrc", ".swcrc", ".jshintrc", "composer.lock", "flake.lock"],
        codeBlockNames: ["json", "jsonc", "json5", "jsonl", "ndjson"], grammar: .code(.json))
}

extension CodeGrammar {
    static let json = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [.doubleQuoted],
        words: WordTable(literals: ["true", "false", "null"]),
        wordsBeforeParenthesisAreFunctions: false,
        quotedStringsBeforeColonAreKeys: true,
        numbersAreWholeScalars: true)
}

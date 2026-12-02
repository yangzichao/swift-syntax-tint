extension SyntaxLanguage {
    /// TypeScript, from files such as `.ts` and `.tsx`, and Deno or Bun scripts.
    public static let typeScript = SyntaxLanguage(
        id: "typescript", name: "TypeScript", fileExtensions: ["ts", "tsx", "mts", "cts"],
        codeBlockNames: ["typescript", "ts", "tsx", "mts", "cts"], interpreters: ["deno", "bun", "ts-node", "tsx"],
        grammar: .code(.typeScript))
}

extension CodeGrammar {
    static let typeScript = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [.doubleQuoted, .singleQuoted, StringDelimiter("`", spansLines: true)],
        words: WordTable(
            functionNamers: ["function"],
            typeNamers: ["class", "interface", "type", "enum", "namespace"],
            keywords: javaScriptKeywords + [
                "abstract", "accessor", "asserts", "declare", "implements", "infer", "is", "keyof", "module", "override",
                "private", "protected", "public", "readonly", "require", "satisfies", "unique",
            ],
            literals: javaScriptLiterals,
            types: ["any", "bigint", "boolean", "never", "number", "object", "string", "symbol", "unknown"]),
        attributeMarkers: [.word("@", allowsDots: true)],
        extraUnitsAnywhereInWord: [.dollarSign],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)
}

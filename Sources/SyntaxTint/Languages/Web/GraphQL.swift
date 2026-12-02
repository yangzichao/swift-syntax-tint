extension SyntaxLanguage {
    /// GraphQL, from files such as `.graphql` and `.gql`.
    public static let graphQL = SyntaxLanguage(
        id: "graphql", name: "GraphQL", fileExtensions: ["graphql", "graphqls", "gql"], codeBlockNames: ["graphql", "gql"],
        grammar: .code(.graphQL))
}

extension CodeGrammar {
    static let graphQL = CodeGrammar(
        lineComments: [.numberSign],
        strings: [.tripleDoubleQuoted, .doubleQuoted],
        words: WordTable(
            functionNamers: ["query", "mutation", "subscription"],
            typeNamers: ["type", "interface", "enum", "input", "union", "scalar", "fragment", "directive"],
            keywords: ["extend", "implements", "on", "repeatable", "schema"],
            literals: ["true", "false", "null"]),
        attributeMarkers: [.word("@")],
        variableMarkers: [.word("$")],
        capitalizedWords: .types,
        wordsBeforeColonAreKeys: true)
}

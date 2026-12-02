extension SyntaxLanguage {
    /// Less, from `.less` files.
    public static let less = SyntaxLanguage(
        id: "less", name: "Less", fileExtensions: ["less"], codeBlockNames: ["less"], grammar: .styleSheet(.less))
}

extension StyleSheetGrammar {
    static let less = StyleSheetGrammar(allowsLineComments: true, atWordsCanBeVariables: true)
}

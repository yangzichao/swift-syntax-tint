extension SyntaxLanguage {
    /// SCSS, from `.scss` files.
    public static let scss = SyntaxLanguage(
        id: "scss", name: "SCSS", fileExtensions: ["scss"], codeBlockNames: ["scss"], grammar: .styleSheet(.scss))
}

extension StyleSheetGrammar {
    static let scss = StyleSheetGrammar(allowsLineComments: true, dollarWordsAreVariables: true)
}

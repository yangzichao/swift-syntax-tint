extension SyntaxLanguage {
    /// CSS, from `.css` files.
    public static let css = SyntaxLanguage(
        id: "css", name: "CSS", fileExtensions: ["css", "pcss", "postcss"], codeBlockNames: ["css"], grammar: .styleSheet(.css))
}

extension StyleSheetGrammar {
    static let css = StyleSheetGrammar()
}

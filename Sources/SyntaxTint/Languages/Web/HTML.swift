extension SyntaxLanguage {
    public static let html = SyntaxLanguage(
        id: "html", name: "HTML", fileExtensions: ["html", "htm", "xhtml", "vue", "svelte"],
        codeBlockNames: ["html", "htm", "xhtml", "vue", "svelte"], grammar: .markup(.html))
}

extension MarkupGrammar {
    static let html = MarkupGrammar(
        scripts: EmbeddedGrammars(byDefault: .javaScript, byLanguage: ["ts": .typeScript, "tsx": .typeScript]),
        styles: EmbeddedGrammars(byDefault: .css, byLanguage: ["scss": .scss, "less": .less]))
}

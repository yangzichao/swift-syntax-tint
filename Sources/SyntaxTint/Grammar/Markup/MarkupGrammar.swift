struct MarkupGrammar: Sendable {
    var scripts: EmbeddedGrammars<CodeGrammar>?
    var styles: EmbeddedGrammars<StyleSheetGrammar>?
}

struct EmbeddedGrammars<Grammar: Sendable>: Sendable {
    let byDefault: Grammar
    let byLanguage: [String: Grammar]

    func grammar(forLanguage language: String?) -> Grammar {
        language.flatMap { byLanguage[$0.lowercased()] } ?? byDefault
    }
}

struct EmbeddedGrammars<Grammar: Sendable>: Sendable {
    let byDefault: Grammar
    let byLanguage: [String: Grammar]

    func grammar(forLanguage language: String?) -> Grammar {
        language.flatMap { byLanguage[$0.lowercased()] } ?? byDefault
    }
}

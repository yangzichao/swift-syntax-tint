struct MarkupGrammar: Sendable {
    var scripts: EmbeddedGrammars<CodeGrammar>?
    var styles: EmbeddedGrammars<StyleSheetGrammar>?
}

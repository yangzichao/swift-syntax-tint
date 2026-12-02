enum Grammar: Sendable {
    case code(CodeGrammar)
    case markup(MarkupGrammar)
    case styleSheet(StyleSheetGrammar)

    func tokens(in text: SourceText) -> [SyntaxToken] {
        switch self {
        case .code(let grammar): CodeScanner.tokens(in: text, grammar: grammar)
        case .markup(let grammar): MarkupScanner.tokens(in: text, grammar: grammar)
        case .styleSheet(let grammar): StyleSheetScanner.tokens(in: text, grammar: grammar)
        }
    }
}

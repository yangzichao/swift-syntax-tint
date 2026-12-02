struct StyleSheetScanner {
    let grammar: StyleSheetGrammar
    let text: SourceText
    var tokens: [SyntaxToken] = []
    var index: Int
    var braceDepth = 0
    var isInValue = false
    var isInAtRulePrelude = false
    var isInAttributeSelector = false
    var preludeNamesFunction = false

    static func tokens(in text: SourceText, grammar: StyleSheetGrammar) -> [SyntaxToken] {
        var scanner = Self(grammar: grammar, text: text)
        scanner.scan()
        return scanner.tokens
    }

    private init(grammar: StyleSheetGrammar, text: SourceText) {
        self.grammar = grammar
        self.text = text
        index = text.start
        tokens.reserveCapacity((text.end - text.start) / Self.typicalUnitsPerToken)
    }

    private static let typicalUnitsPerToken = 6

    private mutating func scan() {
        while index < text.end {
            let unit = text[index]
            if unit.isWhitespace {
                index += 1
                continue
            }
            if scanComment() || scanString() || scanMarker() || scanNumber() || scanWord() { continue }
            updatePlace(after: unit)
            index += 1
        }
    }

    private mutating func updatePlace(after unit: UInt16) {
        switch unit {
        case .leftCurlyBracket:
            braceDepth += 1
            leaveStatement()
        case .rightCurlyBracket:
            braceDepth = max(braceDepth - 1, 0)
            leaveStatement()
        case .semicolon:
            leaveStatement()
        case .leftSquareBracket where !isInValue:
            isInAttributeSelector = true
        case .rightSquareBracket:
            isInAttributeSelector = false
        default:
            break
        }
    }

    private mutating func leaveStatement() {
        isInValue = false
        isInAtRulePrelude = false
        preludeNamesFunction = false
    }

    mutating func emit(_ kind: SyntaxTokenKind, _ range: Range<Int>) {
        tokens.append(kind, range)
        index = max(range.upperBound, index + 1)
    }

    mutating func enterValueIfColonFollows() {
        let colon = text.skippingSpacesAndTabs(from: index)
        guard text[colon] == .colon else { return }
        index = colon + 1
        isInValue = true
    }

    func startsWord(at position: Int) -> Bool {
        let unit = text[position]
        if unit.startsWord { return true }
        guard unit == .hyphen else { return false }
        let next = text[position + 1]
        return next.startsWord || next == .hyphen
    }

    func endOfWord(from start: Int) -> Int {
        var end = start
        while end < text.end, text[end].continuesWord || text[end] == .hyphen { end += 1 }
        return end
    }
}

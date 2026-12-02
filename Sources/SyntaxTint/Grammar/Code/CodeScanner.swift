struct CodeScanner {
    let grammar: CodeGrammar
    let text: SourceText
    let stringDelimitersLongestFirst: [StringDelimiter]
    var tokens: [SyntaxToken] = []
    var index: Int
    var isAtLineStart = true
    var currentWordStartsLine = false
    var pendingNameKind: SyntaxTokenKind?

    static func tokens(in text: SourceText, grammar: CodeGrammar) -> [SyntaxToken] {
        var scanner = Self(grammar: grammar, text: text)
        scanner.scan()
        return scanner.tokens
    }

    private init(grammar: CodeGrammar, text: SourceText) {
        self.grammar = grammar
        self.text = text
        stringDelimitersLongestFirst = grammar.strings.sorted { first, second in
            (first.open.count, first.opening.needsPrefix ? 1 : 0) > (second.open.count, second.opening.needsPrefix ? 1 : 0)
        }
        index = text.start
        tokens.reserveCapacity((text.end - text.start) / Self.typicalUnitsPerToken)
    }

    private mutating func scan() {
        scanShebang()
        while index < text.end {
            let unit = text[index]
            if unit.isLineBreak {
                isAtLineStart = true
                index += 1
                continue
            }
            if unit.isWhitespace {
                index += 1
                continue
            }
            let startsLine = isAtLineStart
            isAtLineStart = false
            currentWordStartsLine = startsLine
            if startsLine, scanLineLeadingConstruct() { continue }
            if scanComment() || scanString() || scanAttribute() || scanVariable() || scanSymbol() || scanNumber() || scanWord() {
                continue
            }
            if unit != .period { pendingNameKind = nil }
            index += 1
        }
    }

    private mutating func scanShebang() {
        guard text.start == 0, text.hasPrefix(Self.shebang, at: 0) else { return }
        let end = text.endOfLine(from: 0)
        tokens.append(.comment, 0..<end)
        index = end
    }

    private static let shebang = "#!".utf16Units
    private static let typicalUnitsPerToken = 8

    func continuesWord(_ unit: UInt16) -> Bool {
        unit.continuesWord || grammar.extraUnitsAfterWordStart.contains(unit) || grammar.extraUnitsAnywhereInWord.contains(unit)
    }

    func startsWord(_ unit: UInt16) -> Bool {
        unit.startsWord || grammar.extraUnitsAnywhereInWord.contains(unit)
    }

    func endOfWord(from start: Int) -> Int {
        var end = start
        while end < text.end, continuesWord(text[end]) { end += 1 }
        return end
    }
}

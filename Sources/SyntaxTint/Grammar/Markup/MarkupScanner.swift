struct MarkupScanner {
    let grammar: MarkupGrammar
    let text: SourceText
    var tokens: [SyntaxToken] = []
    var index: Int

    static func tokens(in text: SourceText, grammar: MarkupGrammar) -> [SyntaxToken] {
        var scanner = MarkupScanner(grammar: grammar, text: text)
        scanner.scan()
        return scanner.tokens
    }

    private init(grammar: MarkupGrammar, text: SourceText) {
        self.grammar = grammar
        self.text = text
        index = text.start
        tokens.reserveCapacity((text.end - text.start) / 8)
    }

    private mutating func scan() {
        while index < text.end {
            let unit = text[index]
            if unit == .lessThanSign, scanSection() || scanTag() { continue }
            if unit == .ampersand, scanEntity() { continue }
            index += 1
        }
    }

    private mutating func scanSection() -> Bool {
        for section in Self.delimitedSections where text.hasPrefix(section.open, at: index) {
            let closeStart = text.firstIndex(of: section.close, from: index + section.open.count)
            let end = closeStart.map { $0 + section.close.count } ?? text.end
            tokens.append(section.kind, index..<end)
            index = end
            return true
        }
        guard text[index + 1] == .exclamationMark, text[index + 2].isASCIILetter else { return false }
        let wordEnd = endOfName(from: index + 2)
        tokens.append(.keyword, index + 2..<wordEnd)
        index = wordEnd
        while index < text.end, text[index] != .greaterThanSign, text[index] != .lessThanSign {
            if text[index] == .quotationMark || text[index] == .apostrophe {
                scanQuotedValue()
            } else {
                index += 1
            }
        }
        return true
    }

    private static let delimitedSections: [(open: [UInt16], close: [UInt16], kind: SyntaxTokenKind)] = [
        ("<!--".utf16Units, "-->".utf16Units, .comment),
        ("<![CDATA[".utf16Units, "]]>".utf16Units, .string),
        ("<?".utf16Units, "?>".utf16Units, .attribute),
    ]

    private mutating func scanEntity() -> Bool {
        var end = index + 1
        if text[end] == .numberSign { end += 1 }
        let nameStart = end
        while end < text.end, end - index < Self.longestEntity, text[end].continuesWord { end += 1 }
        guard end > nameStart, text[end] == .semicolon else { return false }
        tokens.append(.literal, index..<end + 1)
        index = end + 1
        return true
    }

    private static let longestEntity = 32

    func endOfName(from start: Int) -> Int {
        var end = start
        while end < text.end, Self.continuesName(text[end]) { end += 1 }
        return end
    }

    static func continuesName(_ unit: UInt16) -> Bool {
        unit.continuesWord || unit == .hyphen || unit == .colon || unit == .period
    }

    mutating func scanQuotedValue() {
        let quote = text[index]
        var end = index + 1
        while end < text.end, text[end] != quote { end += 1 }
        end = min(end + 1, text.end)
        tokens.append(.string, index..<end)
        index = end
    }
}

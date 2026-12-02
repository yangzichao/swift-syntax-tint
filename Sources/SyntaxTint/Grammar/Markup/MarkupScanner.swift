struct MarkupScanner {
    let grammar: MarkupGrammar
    let text: SourceText
    var tokens: [SyntaxToken] = []
    var index: Int

    static func tokens(in text: SourceText, grammar: MarkupGrammar) -> [SyntaxToken] {
        var scanner = Self(grammar: grammar, text: text)
        scanner.scan()
        return scanner.tokens
    }

    private init(grammar: MarkupGrammar, text: SourceText) {
        self.grammar = grammar
        self.text = text
        index = text.start
        tokens.reserveCapacity((text.end - text.start) / Self.typicalUnitsPerToken)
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
        let wordStart = index + Self.declarationOpen.count
        guard text.hasPrefix(Self.declarationOpen, at: index), text[wordStart].isASCIILetter else { return false }
        let wordEnd = endOfName(from: wordStart)
        tokens.append(.keyword, wordStart..<wordEnd)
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

    private struct DelimitedSection {
        let open: [UInt16]
        let close: [UInt16]
        let kind: SyntaxTokenKind

        init(_ open: String, _ close: String, kind: SyntaxTokenKind) {
            self.open = open.utf16Units
            self.close = close.utf16Units
            self.kind = kind
        }
    }

    private static let delimitedSections = [
        DelimitedSection("<!--", "-->", kind: .comment),
        DelimitedSection("<![CDATA[", "]]>", kind: .string),
        DelimitedSection("<?", "?>", kind: .attribute),
    ]
    private static let declarationOpen = "<!".utf16Units
    private static let typicalUnitsPerToken = 8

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

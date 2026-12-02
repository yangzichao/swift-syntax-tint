extension MarkupScanner {
    mutating func scanTag() -> Bool {
        let isEndTag = text.hasPrefix(Self.endTagOpen, at: index)
        let nameStart = index + (isEndTag ? Self.endTagOpen.count : 1)
        guard text[nameStart].startsWord else { return false }
        let nameEnd = endOfName(from: nameStart)
        tokens.append(.tag, nameStart..<nameEnd)
        index = nameEnd
        let attributes = scanAttributes()
        if !isEndTag, attributes.ending == .open {
            scanEmbeddedContent(ofElementNamed: text.string(nameStart..<nameEnd).lowercased(), language: attributes.language)
        }
        return true
    }

    private static let endTagOpen = "</".utf16Units
    private static let selfClosingTagEnd = "/>".utf16Units

    private enum TagEnding {
        case open
        case selfClosing
        case unclosed
    }

    private mutating func scanAttributes() -> (ending: TagEnding, language: String?) {
        var language: String?
        while index < text.end {
            let unit = text[index]
            if unit.isWhitespace {
                index += 1
            } else if unit == .greaterThanSign {
                index += 1
                return (.open, language)
            } else if text.hasPrefix(Self.selfClosingTagEnd, at: index) {
                index += Self.selfClosingTagEnd.count
                return (.selfClosing, language)
            } else if unit == .lessThanSign {
                return (.unclosed, language)
            } else if Self.startsAttributeName(unit) {
                let attribute = scanAttribute()
                if attribute.name == "lang" { language = attribute.value }
            } else {
                index += 1
            }
        }
        return (.unclosed, language)
    }

    private static func startsAttributeName(_ unit: UInt16) -> Bool {
        !unit.isWhitespace && !unitsEndingAttributeName.contains(unit)
    }

    private static let unitsEndingAttributeName: Set<UInt16> = [
        .outsideText, .greaterThanSign, .slash, .equalsSign, .quotationMark, .apostrophe, .lessThanSign,
    ]

    /// Vue's `:value`, `@click`, and `#default` are names too.
    private mutating func scanAttribute() -> (name: String, value: String?) {
        let nameStart = index
        while index < text.end, Self.startsAttributeName(text[index]) { index += 1 }
        let name = text.string(nameStart..<index).lowercased()
        tokens.append(.key, nameStart..<index)
        let equalsSign = skippingWhitespace(from: index)
        guard text[equalsSign] == .equalsSign else { return (name, nil) }
        index = skippingWhitespace(from: equalsSign + 1)
        let valueStart = index
        if text[index] == .quotationMark || text[index] == .apostrophe {
            scanQuotedValue()
            return (name, text.string(valueStart + 1..<max(index - 1, valueStart + 1)))
        }
        while index < text.end, !text[index].isWhitespace, text[index] != .greaterThanSign { index += 1 }
        tokens.append(.string, valueStart..<index)
        return (name, text.string(valueStart..<index))
    }

    private func skippingWhitespace(from start: Int) -> Int {
        var position = start
        while text[position].isWhitespace { position += 1 }
        return position
    }

    private mutating func scanEmbeddedContent(ofElementNamed name: String, language: String?) {
        let contentTokens: (SourceText) -> [SyntaxToken]
        switch name {
        case "script":
            guard let scripts = grammar.scripts else { return }
            let scriptGrammar = scripts.grammar(forLanguage: language)
            contentTokens = { CodeScanner.tokens(in: $0, grammar: scriptGrammar) }
        case "style":
            guard let styles = grammar.styles else { return }
            let styleGrammar = styles.grammar(forLanguage: language)
            contentTokens = { StyleSheetScanner.tokens(in: $0, grammar: styleGrammar) }
        default:
            return
        }
        let endTag = "</\(name)".utf16Units
        var contentEnd = index
        while contentEnd < text.end, !text.hasPrefixIgnoringCase(endTag, at: contentEnd) { contentEnd += 1 }
        tokens.append(contentsOf: contentTokens(text.limited(to: index..<contentEnd)))
        index = contentEnd
    }
}

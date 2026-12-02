extension StyleSheetScanner {
    mutating func scanWord() -> Bool {
        guard startsWord(at: index) else { return false }
        let wordRange = index..<endOfWord(from: index)
        let next = text[wordRange.upperBound]
        if isInAttributeSelector {
            emit(.key, wordRange)
        } else if isInValue || isInAtRulePrelude, next == .leftParenthesis {
            preludeNamesFunction = false
            emit(.function, wordRange)
            scanUnquotedURL(after: wordRange)
        } else if isInValue {
            emit(text.hasPrefix(Self.customPropertyPrefix, at: wordRange.lowerBound) ? .variable : .literal, wordRange)
        } else if isInAtRulePrelude {
            scanPreludeWord(wordRange)
        } else if text[wordRange.lowerBound - 1] == .ampersand {
            emit(.type, wordRange)
        } else if braceDepth > 0, isPropertyName(endingAt: wordRange.upperBound) {
            emit(.key, wordRange)
            enterValueIfColonFollows()
        } else {
            emit(.tag, wordRange)
        }
        return true
    }

    private static let customPropertyPrefix = "--".utf16Units

    private mutating func scanPreludeWord(_ wordRange: Range<Int>) {
        if preludeNamesFunction {
            preludeNamesFunction = false
            emit(.function, wordRange)
        } else if text[text.skippingSpacesAndTabs(from: wordRange.upperBound)] == .colon {
            emit(.key, wordRange)
        } else {
            emit(.literal, wordRange)
        }
    }

    /// `url(images/a.png)`, whose path has no quotes and may hold `//`.
    private mutating func scanUnquotedURL(after wordRange: Range<Int>) {
        guard text.string(wordRange).lowercased() == "url" else { return }
        let pathStart = text.skippingSpacesAndTabs(from: wordRange.upperBound + 1)
        guard text[pathStart] != .quotationMark, text[pathStart] != .apostrophe else { return }
        var pathEnd = pathStart
        while pathEnd < text.end, text[pathEnd] != .rightParenthesis, !text[pathEnd].isLineBreak { pathEnd += 1 }
        tokens.append(.string, text.trimmingTrailingSpacesAndTabs(pathStart..<pathEnd))
        index = pathEnd
    }

    private func isPropertyName(endingAt end: Int) -> Bool {
        let colon = text.skippingSpacesAndTabs(from: end)
        guard text[colon] == .colon, text[colon + 1] != .colon else { return false }
        let limit = min(colon + Self.longestDeclarationLookahead, text.end)
        var position = colon + 1
        while position < limit {
            switch text[position] {
            case .semicolon, .rightCurlyBracket:
                return true
            case .leftCurlyBracket where text[position - 1] != .numberSign:
                return false
            case .quotationMark, .apostrophe:
                position = endOfString(openingAt: position)
                continue
            default:
                break
            }
            position += 1
        }
        return true
    }

    private static let longestDeclarationLookahead = 2_048
}

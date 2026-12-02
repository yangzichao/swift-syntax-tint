extension CodeScanner {
    mutating func scanLineLeadingConstruct() -> Bool {
        if grammar.lineLeadingNumberSignStartsDirective, text[index] == .numberSign, scanDirective() { return true }
        if grammar.lineLeadingSectionsAreTypes, text[index] == .leftSquareBracket, let end = endOfSection() {
            emit(.type, index..<end)
            return true
        }
        switch grammar.lineLeadingKeys {
        case .beforeColon:
            if scanKeyBeforeColon() { return true }
        case .beforeEquals(let allowsSpaces, let leadingKeyword):
            if scanKeyBeforeEquals(allowsSpaces: allowsSpaces, leadingKeyword: leadingKeyword) { return true }
        case nil:
            break
        }
        if grammar.lineLeadingTargetsAreFunctions, text.isAtStartOfLine(index), scanMakeTarget() { return true }
        return false
    }

    private mutating func scanDirective() -> Bool {
        let nameStart = text.skippingSpacesAndTabs(from: index + 1)
        guard startsWord(text[nameStart]) else { return false }
        let nameEnd = endOfWord(from: nameStart)
        emit(.attribute, index..<nameEnd)
        let name = text.string(nameStart..<nameEnd)
        let headerStart = text.skippingSpacesAndTabs(from: nameEnd)
        guard name == "include" || name == "import", text[headerStart] == .lessThanSign else { return true }
        var headerEnd = headerStart + 1
        while headerEnd < text.end, !text[headerEnd].isLineBreak, text[headerEnd] != .greaterThanSign { headerEnd += 1 }
        if text[headerEnd] == .greaterThanSign { emit(.string, headerStart..<headerEnd + 1) }
        return true
    }

    private func endOfSection() -> Int? {
        var close = index + 1
        while close < text.end, !text[close].isLineBreak, text[close] != .rightSquareBracket { close += 1 }
        guard text[close] == .rightSquareBracket else { return nil }
        while text[close + 1] == .rightSquareBracket { close += 1 }
        let afterSection = text.skippingSpacesAndTabs(from: close + 1)
        let next = text[afterSection]
        guard next == .outsideText || next.isLineBreak || next == .numberSign || next == .semicolon else { return nil }
        return close + 1
    }

    private mutating func scanKeyBeforeColon() -> Bool {
        var keyStart = index
        var passedListMarker = false
        while text[keyStart] == .hyphen, text[keyStart + 1].isWhitespace {
            keyStart = text.skippingSpacesAndTabs(from: keyStart + 1)
            passedListMarker = true
        }
        if let keyEnd = endOfPlainKey(from: keyStart) {
            tokens.append(.key, text.trimmingTrailingSpacesAndTabs(keyStart..<keyEnd))
            index = keyEnd
            scanBlockScalar(afterColon: keyEnd, keyColumn: keyStart - text.startOfLine(containing: keyStart))
            return true
        }
        guard passedListMarker else { return false }
        index = keyStart
        return true
    }

    /// The colon that ends a YAML key: one followed by a space or the line's end, before any comment.
    private func endOfPlainKey(from start: Int) -> Int? {
        let first = text[start]
        guard first != .outsideText, !first.isWhitespace, !Self.unitsStartingNoPlainKey.contains(first) else { return nil }
        var position = start
        while position < text.end, !text[position].isLineBreak {
            let unit = text[position]
            if unit == .colon, text[position + 1].isWhitespace || position + 1 == text.end { return position }
            if unit == .numberSign, text[position - 1].isSpaceOrTab { return nil }
            position += 1
        }
        return nil
    }

    private static let unitsStartingNoPlainKey: Set<UInt16> = Set("#'\"[]{}&*!|>%@`,".utf16)

    private mutating func scanKeyBeforeEquals(allowsSpaces: Bool, leadingKeyword: String?) -> Bool {
        var keyStart = index
        var passedKeyword = false
        if let leadingKeyword {
            let keywordUnits = leadingKeyword.utf16Units
            if text.hasPrefix(keywordUnits, at: index), text[index + keywordUnits.count].isSpaceOrTab {
                tokens.append(.keyword, index..<index + keywordUnits.count)
                keyStart = text.skippingSpacesAndTabs(from: index + keywordUnits.count)
                passedKeyword = true
            }
        }
        var keyEnd = keyStart
        while continuesWord(text[keyEnd]) || text[keyEnd] == .period || text[keyEnd] == .hyphen { keyEnd += 1 }
        var equalsSign = allowsSpaces ? text.skippingSpacesAndTabs(from: keyEnd) : keyEnd
        if Self.assignmentOperatorPrefixes.contains(text[equalsSign]), text[equalsSign + 1] == .equalsSign { equalsSign += 1 }
        guard keyEnd > keyStart, text[equalsSign] == .equalsSign, text[equalsSign + 1] != .equalsSign else {
            guard passedKeyword else { return false }
            index = keyStart
            return true
        }
        tokens.append(.key, keyStart..<keyEnd)
        index = keyEnd
        return true
    }

    private static let assignmentOperatorPrefixes: Set<UInt16> = [.colon, .questionMark, .plusSign, .exclamationMark]

    /// `build test: deps`, at the line's very start; a recipe line starts with a tab.
    private mutating func scanMakeTarget() -> Bool {
        var colon = index
        while colon < text.end, !text[colon].isLineBreak {
            let unit = text[colon]
            if unit == .equalsSign || unit == .numberSign { return false }
            if unit == .colon { break }
            colon += 1
        }
        guard colon > index, text[colon] == .colon, text[colon + 1] != .equalsSign else { return false }
        tokens.append(.function, text.trimmingTrailingSpacesAndTabs(index..<colon))
        index = colon
        return true
    }
}

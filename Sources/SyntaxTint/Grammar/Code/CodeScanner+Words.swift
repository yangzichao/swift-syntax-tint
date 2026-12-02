extension CodeScanner {
    mutating func scanWord() -> Bool {
        guard startsWord(text[index]) else { return false }
        let wordRange = index..<endOfWord(from: index)
        if let stringEnd = endOfPrefixedString(after: wordRange) {
            emitString(index..<stringEnd)
            return true
        }
        if let kind = kind(ofWord: wordRange) { tokens.append(kind, wordRange) }
        index = wordRange.upperBound
        return true
    }

    private func endOfPrefixedString(after wordRange: Range<Int>) -> Int? {
        guard wordRange.count <= Self.longestStringPrefix, !grammar.stringPrefixes.isEmpty else { return nil }
        let next = text[wordRange.upperBound]
        guard stringDelimitersLongestFirst.contains(where: { $0.open.first == next }) else { return nil }
        let word = text.string(wordRange)
        let prefix = grammar.stringPrefixesIgnoreCase ? word.lowercased() : word
        guard grammar.stringPrefixes.contains(prefix) else { return nil }
        return endOfString(openingAt: wordRange.upperBound, afterPrefix: prefix)
    }

    private static let longestStringPrefix = 3

    private mutating func kind(ofWord wordRange: Range<Int>) -> SyntaxTokenKind? {
        var role = grammar.words.role(of: text, in: wordRange)
        if role?.kind == .keyword, !isKeywordPosition(wordRange) { role = nil }
        if let role, role.kind == .keyword {
            pendingNameKind = role.namesNextWord
            return .keyword
        }
        if let pendingNameKind, text[wordRange.upperBound] != .period {
            self.pendingNameKind = nil
            return pendingNameKind
        }
        return role?.kind ?? kind(ofUnlistedWord: wordRange)
    }

    private func kind(ofUnlistedWord wordRange: Range<Int>) -> SyntaxTokenKind? {
        let next = text[wordRange.upperBound]
        let isCapitalized = text[wordRange.lowerBound].isUppercaseASCIILetter
        if grammar.capitalizedWords == .types, isCapitalized, next == .leftParenthesis { return .type }
        if grammar.wordsBeforeParenthesisAreFunctions, next == .leftParenthesis { return .function }
        if grammar.wordsBeforeExclamationMarkAreFunctions, next == .exclamationMark, text[wordRange.upperBound + 1] != .equalsSign {
            return .function
        }
        if grammar.wordsBeforeColonAreKeys, next == .colon, text[wordRange.upperBound + 1] != .colon { return .key }
        if grammar.wordsBeforeEqualsAreKeys, isFollowedByAssignment(wordRange) { return .key }
        if grammar.upperCaseWordsAreLiterals, isUpperCaseConstant(wordRange) { return .literal }
        if grammar.capitalizedWords != .plain, isCapitalized { return .type }
        return nil
    }

    /// `promise.catch` and `options.default` name members, while `...rest` still spreads.
    private func isKeywordPosition(_ wordRange: Range<Int>) -> Bool {
        if grammar.keywordsOnlyAtLineStart, !currentWordStartsLine { return false }
        let periods = Self.spreadOrRangePeriods
        return text[wordRange.lowerBound - 1] != .period || text.hasPrefix(periods, at: wordRange.lowerBound - periods.count)
    }

    private static let spreadOrRangePeriods = "..".utf16Units
    private static let shortestUpperCaseConstant = 2

    private func isFollowedByAssignment(_ wordRange: Range<Int>) -> Bool {
        let equalsSign = text.skippingSpacesAndTabs(from: wordRange.upperBound)
        return text[equalsSign] == .equalsSign && text[equalsSign + 1] != .equalsSign
    }

    private func isUpperCaseConstant(_ wordRange: Range<Int>) -> Bool {
        guard wordRange.count >= Self.shortestUpperCaseConstant, text[wordRange.lowerBound].isUppercaseASCIILetter else { return false }
        return wordRange.allSatisfy { position in
            let unit = text[position]
            return unit.isUppercaseASCIILetter || unit.isASCIIDigit || unit == .underscore
        }
    }
}

extension StyleSheetScanner {
    mutating func scanMarker() -> Bool {
        switch text[index] {
        case .atSign: scanAtWord()
        case .dollarSign: scanDollarVariable()
        case .numberSign: scanNumberSignWord()
        case .period, .percentSign: scanClassSelector()
        case .exclamationMark: scanImportantFlag()
        case .colon: scanPseudoSelector()
        default: false
        }
    }

    private mutating func scanAtWord() -> Bool {
        guard startsWord(at: index + 1) else { return false }
        let end = endOfWord(from: index + 1)
        let followedByColon = text[text.skippingSpacesAndTabs(from: end)] == .colon
        if grammar.atWordsCanBeVariables, isInValue || followedByColon {
            emit(.variable, index..<end)
            enterValueIfColonFollows()
            return true
        }
        let name = text.string(index + 1..<end)
        emit(.keyword, index..<end)
        isInAtRulePrelude = true
        preludeNamesFunction = Self.atRulesNamingFunctions.contains(name)
        return true
    }

    private static let atRulesNamingFunctions: Set<String> = ["include", "mixin", "function"]

    private mutating func scanDollarVariable() -> Bool {
        guard grammar.dollarWordsAreVariables, startsWord(at: index + 1) else { return false }
        emit(.variable, index..<endOfWord(from: index + 1))
        if !isInAtRulePrelude { enterValueIfColonFollows() }
        return true
    }

    private mutating func scanNumberSignWord() -> Bool {
        if text.hasPrefix(Self.interpolationOpen, at: index) {
            let end = text.endOfBrackets(
                from: index + Self.interpolationOpen.count, opening: .leftCurlyBracket, closing: .rightCurlyBracket, staysOnLine: true)
            emit(.variable, index..<end)
            return true
        }
        let next = text[index + 1]
        guard next.continuesWord || next == .hyphen else { return false }
        emit(isInValue ? .number : .type, index..<endOfWord(from: index + 1))
        return true
    }

    private static let interpolationOpen = "#{".utf16Units

    private mutating func scanClassSelector() -> Bool {
        guard !isInValue, startsWord(at: index + 1) else { return false }
        emit(.type, index..<endOfWord(from: index + 1))
        return true
    }

    private mutating func scanImportantFlag() -> Bool {
        let wordStart = text.skippingSpacesAndTabs(from: index + 1)
        guard text[wordStart].isASCIILetter else { return false }
        emit(.keyword, index..<endOfWord(from: wordStart))
        return true
    }

    private mutating func scanPseudoSelector() -> Bool {
        guard !isInValue, !isInAtRulePrelude else { return false }
        var wordStart = index + 1
        if text[wordStart] == .colon { wordStart += 1 }
        guard startsWord(at: wordStart) else { return false }
        emit(.keyword, index..<endOfWord(from: wordStart))
        return true
    }
}

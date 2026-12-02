extension CodeScanner {
    mutating func scanNumber() -> Bool {
        let previous = text[index - 1]
        guard !continuesWord(previous) else { return false }
        let hasSign = grammar.numbersAreWholeScalars && (text[index] == .hyphen || text[index] == .plusSign)
        let start = hasSign ? index + 1 : index
        let first = text[start]
        let startsWithPeriod =
            first == .period && text[start + 1].isASCIIDigit && !previous.isASCIIDigit
            && ![.period, .rightParenthesis, .rightSquareBracket].contains(previous)
        guard first.isASCIIDigit || startsWithPeriod else { return false }
        var end = endOfDigits(from: start)
        if text[end] == .period, text[end + 1].isASCIIDigit { end = endOfDigits(from: end + 1) }
        if text[end] == UInt16(ascii: "e") || text[end] == UInt16(ascii: "E") {
            let exponentStart = end + 1
            let hasExponentSign = text[exponentStart] == .plusSign || text[exponentStart] == .hyphen
            let exponentDigitsStart = hasExponentSign ? exponentStart + 1 : exponentStart
            if text[exponentDigitsStart].isASCIIDigit { end = endOfDigits(from: exponentDigitsStart) }
        }
        while continuesWord(text[end]) { end += 1 }
        if grammar.numbersAreWholeScalars, !Self.unitsAroundScalars.contains(previous) || !Self.unitsAroundScalars.contains(text[end]) {
            return false
        }
        tokens.append(.number, index..<end)
        index = end
        pendingNameKind = nil
        return true
    }

    /// YAML's `macos-15` and TOML's `1979-05-27` are text, not numbers.
    private static let unitsAroundScalars: Set<UInt16> = [
        .outsideText, .space, .tab, .lineFeed, .carriageReturn, .comma, .colon, .equalsSign, .leftSquareBracket, .rightSquareBracket,
        .leftCurlyBracket, .rightCurlyBracket, .leftParenthesis, .rightParenthesis,
    ]

    private func endOfDigits(from start: Int) -> Int {
        var end = start
        while text[end].isASCIIDigit || text[end] == .underscore { end += 1 }
        return end
    }
}

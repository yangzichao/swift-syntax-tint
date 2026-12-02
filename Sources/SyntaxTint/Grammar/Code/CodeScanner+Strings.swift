extension CodeScanner {
    mutating func scanString() -> Bool {
        guard !continuesWord(text[index - 1]), let end = endOfString(openingAt: index, afterPrefix: nil) else { return false }
        emitString(index..<end)
        return true
    }

    mutating func emitString(_ range: Range<Int>) {
        let isKey =
            grammar.quotedStringsBeforeColonAreKeys && text[text.skippingSpacesAndTabs(from: range.upperBound)] == .colon
        tokens.append(isKey ? .key : .string, range)
        index = range.upperBound
        pendingNameKind = nil
    }

    func endOfString(openingAt start: Int, afterPrefix prefix: String?) -> Int? {
        for delimiter in stringDelimitersLongestFirst
        where delimiter.opens(afterPrefix: prefix) && text.hasPrefix(delimiter.open, at: start) {
            if let end = endOfString(delimiter, openingAt: start) { return end }
        }
        return nil
    }

    private func endOfString(_ delimiter: StringDelimiter, openingAt start: Int) -> Int? {
        let contentStart = start + delimiter.open.count
        if delimiter.isCharacterLiteral { return endOfCharacterLiteral(delimiter, contentStart: contentStart) }
        var position = contentStart
        while position < text.end {
            if text.hasPrefix(delimiter.close, at: position) { return position + delimiter.close.count }
            let unit = text[position]
            if unit == delimiter.escape {
                position = text.endOfEscape(startingAt: position)
                continue
            }
            if unit.isLineBreak, !delimiter.spansLines { return position }
            position += 1
        }
        return text.end
    }

    private func endOfCharacterLiteral(_ delimiter: StringDelimiter, contentStart: Int) -> Int? {
        let first = text[contentStart]
        if first == delimiter.escape {
            let limit = min(contentStart + Self.longestEscapedCharacterLength + delimiter.close.count, text.end)
            var position = text.endOfEscape(startingAt: contentStart)
            while position < limit, !text[position].isLineBreak {
                if text.hasPrefix(delimiter.close, at: position) { return position + delimiter.close.count }
                position += 1
            }
            return nil
        }
        guard first != .outsideText, !first.isLineBreak, !text.hasPrefix(delimiter.close, at: contentStart) else { return nil }
        let characterEnd = contentStart + (first.isHighSurrogate ? UnitLength.surrogatePair : 1)
        return text.hasPrefix(delimiter.close, at: characterEnd) ? characterEnd + delimiter.close.count : nil
    }

    private static let longestEscapedCharacterLength = #"\u{10FFFF}"#.utf16.count
}

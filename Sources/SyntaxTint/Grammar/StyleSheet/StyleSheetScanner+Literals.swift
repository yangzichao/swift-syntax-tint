extension StyleSheetScanner {
    mutating func scanComment() -> Bool {
        if text.hasPrefix(Self.blockCommentOpen, at: index) {
            let close = text.firstIndex(of: Self.blockCommentClose, from: index + Self.blockCommentOpen.count)
            emit(.comment, index..<(close.map { $0 + Self.blockCommentClose.count } ?? text.end))
            return true
        }
        guard grammar.allowsLineComments, text[index] == .slash, text[index + 1] == .slash else { return false }
        let previous = text[index - 1]
        guard previous == .outsideText || previous.isWhitespace || [.semicolon, .leftCurlyBracket, .rightCurlyBracket].contains(previous)
        else { return false }
        emit(.comment, index..<text.endOfLine(from: index))
        return true
    }

    private static let blockCommentOpen = "/*".utf16Units
    private static let blockCommentClose = "*/".utf16Units

    mutating func scanString() -> Bool {
        let quote = text[index]
        guard quote == .quotationMark || quote == .apostrophe else { return false }
        emit(.string, index..<endOfString(openingAt: index))
        return true
    }

    func endOfString(openingAt start: Int) -> Int {
        let quote = text[start]
        var position = start + 1
        while position < text.end {
            let unit = text[position]
            if unit == quote { return position + 1 }
            if unit.isLineBreak { return position }
            position = unit == .backslash ? text.endOfEscape(startingAt: position) : position + 1
        }
        return text.end
    }

    mutating func scanNumber() -> Bool {
        var start = index
        let previous = text[index - 1]
        guard !previous.continuesWord, previous != .hyphen else { return false }
        if text[start] == .hyphen || text[start] == .plusSign {
            guard previous != .rightParenthesis else { return false }
            start += 1
        }
        let first = text[start]
        guard first.isASCIIDigit || (first == .period && text[start + 1].isASCIIDigit) else { return false }
        var end = start
        while text[end].isASCIIDigit { end += 1 }
        if text[end] == .period, text[end + 1].isASCIIDigit {
            end += 1
            while text[end].isASCIIDigit { end += 1 }
        }
        while text[end].isASCIILetter { end += 1 }
        if text[end] == .percentSign { end += 1 }
        emit(.number, index..<end)
        return true
    }
}

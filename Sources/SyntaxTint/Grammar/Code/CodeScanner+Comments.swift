extension CodeScanner {
    mutating func scanComment() -> Bool {
        for delimiter in grammar.blockComments where text.hasPrefix(delimiter.open, at: index) {
            let end = endOfBlockComment(delimiter)
            tokens.append(.comment, index..<end)
            index = end
            return true
        }
        for marker in grammar.lineComments where text.hasPrefix(marker.text, at: index) {
            guard canStartLineComment(marker.start, after: text[index - 1]) else { continue }
            let end = text.endOfLine(from: index)
            tokens.append(.comment, index..<end)
            index = end
            return true
        }
        return false
    }

    private func endOfBlockComment(_ delimiter: BlockCommentDelimiter) -> Int {
        var depth = 1
        var position = index + delimiter.open.count
        while position < text.end {
            if delimiter.nests, text.hasPrefix(delimiter.open, at: position) {
                depth += 1
                position += delimiter.open.count
            } else if text.hasPrefix(delimiter.close, at: position) {
                depth -= 1
                position += delimiter.close.count
                if depth == 0 { return position }
            } else {
                position += 1
            }
        }
        return text.end
    }

    private func canStartLineComment(_ start: LineCommentMarker.Start, after previous: UInt16) -> Bool {
        switch start {
        case .anywhere: true
        case .afterSpace: previous == .outsideText || previous.isWhitespace
        case .afterSpaceOrShellOperator:
            previous == .outsideText || previous.isWhitespace || Self.shellOperators.contains(previous)
        }
    }

    private static let shellOperators: Set<UInt16> = [.semicolon, .verticalLine, .ampersand, .leftParenthesis]
}

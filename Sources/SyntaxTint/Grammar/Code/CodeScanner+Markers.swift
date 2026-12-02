extension CodeScanner {
    mutating func scanAttribute() -> Bool {
        for marker in grammar.attributeMarkers {
            switch marker {
            case .word(let prefix, let allowsDots):
                let wordStart = index + prefix.count
                guard text.hasPrefix(prefix, at: index), !continuesWord(text[index - 1]), startsWord(text[wordStart]) else { continue }
                var end = endOfWord(from: wordStart)
                while allowsDots, text[end] == .period, startsWord(text[end + 1]) { end = endOfWord(from: end + 1) }
                emit(.attribute, index..<end)
                return true
            case .bracketed(let open, let nestingOpen, let close):
                guard text.hasPrefix(open, at: index) else { continue }
                let end = text.endOfBrackets(from: index + open.count, opening: nestingOpen, closing: close, staysOnLine: false)
                emit(.attribute, index..<end)
                return true
            }
        }
        return false
    }

    mutating func scanVariable() -> Bool {
        for marker in grammar.variableMarkers {
            switch marker {
            case .braced(let open, let nestingOpen, let close):
                guard text.hasPrefix(open, at: index) else { continue }
                let end = text.endOfBrackets(from: index + open.count, opening: nestingOpen, closing: close, staysOnLine: true)
                emit(.variable, index..<end)
                return true
            case .word(let prefix):
                let wordStart = index + prefix.count
                guard text.hasPrefix(prefix, at: index), !continuesWord(text[index - 1]), startsWord(text[wordStart]) else { continue }
                emit(.variable, index..<endOfWord(from: wordStart))
                return true
            case .special(let prefix, let units):
                let specialUnit = index + 1
                guard text[index] == prefix, units.contains(text[specialUnit]) else { continue }
                emit(.variable, index..<specialUnit + 1)
                return true
            }
        }
        return false
    }

    mutating func scanSymbol() -> Bool {
        guard let marker = grammar.symbolMarker, text[index] == marker, startsWord(text[index + 1]) else { return false }
        let previous = text[index - 1]
        guard previous != marker, !continuesWord(previous) else { return false }
        emit(.literal, index..<endOfWord(from: index + 1))
        return true
    }

    mutating func emit(_ kind: SyntaxTokenKind, _ range: Range<Int>) {
        tokens.append(kind, range)
        index = max(range.upperBound, index + 1)
        pendingNameKind = nil
    }
}

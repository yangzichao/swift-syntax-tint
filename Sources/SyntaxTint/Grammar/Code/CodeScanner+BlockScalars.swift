extension CodeScanner {
    /// The lines of a YAML `|` or `>` block scalar are text, so a script under `run: |` doesn't turn its colons into
    /// keys. They are the lines after the key's that are indented past the key, with blank lines among them.
    mutating func scanBlockScalar(afterColon colon: Int, keyColumn: Int) {
        var position = text.skippingSpacesAndTabs(from: colon + 1)
        guard text[position] == .verticalLine || text[position] == .greaterThanSign else { return }
        position += 1
        while text[position] == .hyphen || text[position] == .plusSign || text[position].isASCIIDigit { position += 1 }
        position = text.skippingSpacesAndTabs(from: position)
        guard text[position].isLineBreak else { return }
        let contentStart = text.startOfNextLine(after: position)
        var lineStart = contentStart
        var contentEnd = contentStart
        while lineStart < text.end {
            let lineEnd = text.endOfLine(from: lineStart)
            let firstVisible = text.skippingSpacesAndTabs(from: lineStart)
            if firstVisible < lineEnd {
                guard firstVisible - lineStart > keyColumn else { break }
                contentEnd = lineEnd
            }
            lineStart = text.startOfNextLine(after: lineEnd)
        }
        guard contentEnd > contentStart else { return }
        tokens.append(.string, contentStart..<contentEnd)
        index = contentEnd
    }
}

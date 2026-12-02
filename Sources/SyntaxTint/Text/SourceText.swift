struct SourceText {
    let units: [UInt16]
    let start: Int
    let end: Int

    init(units: [UInt16], start: Int = 0, end: Int? = nil) {
        self.units = units
        self.start = start
        self.end = end ?? units.count
    }

    func limited(to range: Range<Int>) -> Self {
        Self(units: units, start: range.lowerBound, end: range.upperBound)
    }

    subscript(index: Int) -> UInt16 {
        index >= start && index < end ? units[index] : .outsideText
    }

    func hasPrefix(_ pattern: [UInt16], at index: Int) -> Bool {
        guard index >= start, index + pattern.count <= end else { return false }
        for offset in pattern.indices where units[index + offset] != pattern[offset] {
            return false
        }
        return true
    }

    func hasPrefixIgnoringCase(_ lowercasedPattern: [UInt16], at index: Int) -> Bool {
        guard index >= start, index + lowercasedPattern.count <= end else { return false }
        for offset in lowercasedPattern.indices where units[index + offset].asciiLowercased != lowercasedPattern[offset] {
            return false
        }
        return true
    }

    func firstIndex(of pattern: [UInt16], from index: Int) -> Int? {
        var candidate = index
        while candidate + pattern.count <= end {
            if hasPrefix(pattern, at: candidate) { return candidate }
            candidate += 1
        }
        return nil
    }

    func endOfLine(from index: Int) -> Int {
        var position = index
        while position < end, !units[position].isLineBreak { position += 1 }
        return position
    }

    func startOfLine(containing index: Int) -> Int {
        var position = index
        while position > start, !units[position - 1].isLineBreak { position -= 1 }
        return position
    }

    func startOfNextLine(after lineBreak: Int) -> Int {
        hasPrefix(Self.carriageReturnLineFeed, at: lineBreak) ? lineBreak + Self.carriageReturnLineFeed.count : lineBreak + 1
    }

    private static let carriageReturnLineFeed = "\r\n".utf16Units

    /// After a backslash, a line break such as `\r\n` or a character outside the Basic Multilingual Plane is one unit
    /// to skip, not two.
    func endOfEscape(startingAt escape: Int) -> Int {
        let escaped = escape + 1
        if self[escaped].isLineBreak { return startOfNextLine(after: escaped) }
        return escaped + (self[escaped].isHighSurrogate ? UnitLength.surrogatePair : 1)
    }

    func isAtStartOfLine(_ index: Int) -> Bool {
        index == start || self[index - 1].isLineBreak
    }

    func skippingSpacesAndTabs(from index: Int) -> Int {
        var position = index
        while self[position].isSpaceOrTab { position += 1 }
        return position
    }

    func trimmingTrailingSpacesAndTabs(_ range: Range<Int>) -> Range<Int> {
        var upperBound = range.upperBound
        while upperBound > range.lowerBound, self[upperBound - 1].isSpaceOrTab { upperBound -= 1 }
        return range.lowerBound..<upperBound
    }

    func string(_ range: Range<Int>) -> String {
        String(decoding: units[range], as: UTF16.self)
    }

    func endOfBrackets(from index: Int, opening: UInt16, closing: UInt16, staysOnLine: Bool) -> Int {
        var depth = 1
        var position = index
        while position < end {
            let unit = units[position]
            if staysOnLine, unit.isLineBreak { return position }
            if unit == opening, opening != closing {
                depth += 1
            } else if unit == closing {
                depth -= 1
                if depth == 0 { return position + 1 }
            }
            position += 1
        }
        return end
    }
}

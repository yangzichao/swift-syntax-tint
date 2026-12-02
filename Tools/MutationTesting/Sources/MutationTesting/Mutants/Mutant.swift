struct Mutant: Codable, Sendable {
    enum Operation: String, Codable, Sendable {
        case swappedOperator = "operator swapped"
        case removedNegation = "negation removed"
        case flippedBoolean = "boolean flipped"
        case changedInteger = "integer changed"
        case emptiedString = "string emptied"
        case removedStatement = "statement removed"
    }

    private static let longestShownCode = 80

    let file: String
    let line: Int
    let column: Int
    let byteRange: Range<Int>
    let original: String
    let replacement: String
    let operation: Operation

    var location: String { "\(file):\(line):\(column)" }

    var summary: String {
        let shownOriginal = Self.shown(original)
        if operation == .removedStatement { return "\(operation.rawValue): `\(shownOriginal)`" }
        return "\(operation.rawValue): `\(shownOriginal)` → `\(Self.shown(replacement))`"
    }

    func applied(to source: [UInt8]) -> [UInt8] {
        var mutated = source
        mutated.replaceSubrange(byteRange, with: Array(replacement.utf8))
        return mutated
    }

    func matches(_ source: [UInt8]) -> Bool {
        byteRange.upperBound <= source.count && source[byteRange].elementsEqual(original.utf8)
    }

    private static func shown(_ code: String) -> String {
        let oneLine = code.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        return oneLine.count > longestShownCode ? oneLine.prefix(longestShownCode) + "…" : oneLine
    }
}

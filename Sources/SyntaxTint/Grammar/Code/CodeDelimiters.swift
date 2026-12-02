struct LineCommentMarker: Sendable {
    let text: [UInt16]
    let start: LineCommentStart

    init(_ text: String, start: LineCommentStart = .anywhere) {
        self.text = text.utf16Units
        self.start = start
    }
}

enum LineCommentStart: Sendable {
    case anywhere
    case afterSpace
    case afterSpaceOrShellOperator
}

struct BlockCommentDelimiter: Sendable {
    let open: [UInt16]
    let close: [UInt16]
    /// Swift and Rust nest block comments; C closes at the first `*/`.
    let nests: Bool

    init(_ open: String, _ close: String, nests: Bool = false) {
        self.open = open.utf16Units
        self.close = close.utf16Units
        self.nests = nests
    }
}

struct StringDelimiter: Sendable {
    let open: [UInt16]
    let close: [UInt16]
    let escape: UInt16?
    let spansLines: Bool
    let isCharacterLiteral: Bool
    let opening: StringOpening

    init(
        _ open: String, close: String? = nil, escape: Unicode.Scalar? = "\\", spansLines: Bool = false,
        isCharacterLiteral: Bool = false, opening: StringOpening = .anywhere
    ) {
        self.open = open.utf16Units
        self.close = (close ?? open).utf16Units
        self.escape = escape.map { UInt16(ascii: $0) }
        self.spansLines = spansLines
        self.isCharacterLiteral = isCharacterLiteral
        self.opening = opening
    }

    func opens(afterPrefix prefix: String?) -> Bool {
        switch opening {
        case .anywhere: true
        case .onlyAfterPrefix(let prefixes): prefix.map(prefixes.contains) ?? false
        }
    }
}

enum StringOpening: Sendable {
    case anywhere
    case onlyAfterPrefix(Set<String>)

    var needsPrefix: Bool {
        if case .onlyAfterPrefix = self { true } else { false }
    }
}

enum AttributeMarker: Sendable {
    case word(prefix: [UInt16], allowsDots: Bool)
    case bracketed(open: [UInt16], nestingOpen: UInt16, close: UInt16)

    static func word(_ prefix: String, allowsDots: Bool = false) -> AttributeMarker {
        .word(prefix: prefix.utf16Units, allowsDots: allowsDots)
    }

    static func bracketed(_ open: String, close: Unicode.Scalar) -> AttributeMarker {
        let openUnits = open.utf16Units
        return .bracketed(open: openUnits, nestingOpen: openUnits.last ?? 0, close: UInt16(ascii: close))
    }
}

enum VariableMarker: Sendable {
    case word(prefix: [UInt16])
    case braced(open: [UInt16], nestingOpen: UInt16, close: UInt16)
    case special(prefix: UInt16, units: Set<UInt16>)

    static func word(_ prefix: String) -> VariableMarker {
        .word(prefix: prefix.utf16Units)
    }

    static func braced(_ open: String, close: Unicode.Scalar) -> VariableMarker {
        let openUnits = open.utf16Units
        return .braced(open: openUnits, nestingOpen: openUnits.last ?? 0, close: UInt16(ascii: close))
    }

    static func special(_ prefix: Unicode.Scalar, _ units: String) -> VariableMarker {
        .special(prefix: UInt16(ascii: prefix), units: Set(units.utf16))
    }
}

enum LineLeadingKeys: Sendable {
    case beforeColon
    case beforeEquals(allowsSpaces: Bool, leadingKeyword: String?)
}

enum AttributeMarker: Sendable {
    case word(prefix: [UInt16], allowsDots: Bool)
    case bracketed(open: [UInt16], nestingOpen: UInt16, close: UInt16)

    static func word(_ prefix: String, allowsDots: Bool = false) -> Self {
        .word(prefix: prefix.utf16Units, allowsDots: allowsDots)
    }

    static func bracketed(_ open: String, close: Unicode.Scalar) -> Self {
        let openUnits = open.utf16Units
        return .bracketed(open: openUnits, nestingOpen: openUnits.last ?? .outsideText, close: UInt16(ascii: close))
    }
}

enum VariableMarker: Sendable {
    case word(prefix: [UInt16])
    case braced(open: [UInt16], nestingOpen: UInt16, close: UInt16)
    case special(prefix: UInt16, units: Set<UInt16>)

    static func word(_ prefix: String) -> Self {
        .word(prefix: prefix.utf16Units)
    }

    static func braced(_ open: String, close: Unicode.Scalar) -> Self {
        let openUnits = open.utf16Units
        return .braced(open: openUnits, nestingOpen: openUnits.last ?? .outsideText, close: UInt16(ascii: close))
    }

    static func special(_ prefix: Unicode.Scalar, _ units: String) -> Self {
        .special(prefix: UInt16(ascii: prefix), units: Set(units.utf16))
    }
}

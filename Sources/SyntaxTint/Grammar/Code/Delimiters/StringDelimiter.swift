struct StringDelimiter: Sendable {
    enum Opening: Sendable {
        case anywhere
        case onlyAfterPrefix(Set<String>)

        var needsPrefix: Bool {
            if case .onlyAfterPrefix = self { true } else { false }
        }
    }

    let open: [UInt16]
    let close: [UInt16]
    let escape: UInt16?
    let spansLines: Bool
    let isCharacterLiteral: Bool
    let opening: Opening

    init(
        _ open: String, close: String? = nil, escape: Unicode.Scalar? = "\\", spansLines: Bool = false,
        isCharacterLiteral: Bool = false, opening: Opening = .anywhere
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

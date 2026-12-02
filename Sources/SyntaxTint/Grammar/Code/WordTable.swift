struct WordTable: Sendable {
    struct Role: Equatable, Sendable {
        let kind: SyntaxTokenKind
        var namesNextWord: SyntaxTokenKind?
    }

    private struct Entry: Sendable {
        let units: [UInt16]
        let role: Role
    }

    private let entriesByHash: [UInt64: [Entry]]
    private let ignoresCase: Bool

    init(
        functionNamers: [String] = [], typeNamers: [String] = [], keywordPrefixes: [String] = [], keywords: [String] = [],
        literals: [String] = [],
        types: [String] = [], functions: [String] = [], variables: [String] = [], ignoresCase: Bool = false
    ) {
        let groups: [([String], Role)] = [
            (functionNamers, Role(kind: .keyword, namesNextWord: .function)),
            (typeNamers, Role(kind: .keyword, namesNextWord: .type)),
            (keywordPrefixes, Role(kind: .keyword, namesNextWord: .keyword)),
            (keywords, Role(kind: .keyword)),
            (literals, Role(kind: .literal)),
            (types, Role(kind: .type)),
            (functions, Role(kind: .function)),
            (variables, Role(kind: .variable)),
        ]
        var entries: [UInt64: [Entry]] = [:]
        var seenWords: Set<String> = []
        for (words, role) in groups {
            for word in words {
                let key = ignoresCase ? word.lowercased() : word
                guard seenWords.insert(key).inserted else { continue }
                let units = key.utf16Units
                entries[Self.hash(units[...], ignoresCase: ignoresCase), default: []].append(Entry(units: units, role: role))
            }
        }
        entriesByHash = entries
        self.ignoresCase = ignoresCase
    }

    func role(of text: SourceText, in range: Range<Int>) -> Role? {
        let word = text.units[range]
        guard let entries = entriesByHash[Self.hash(word, ignoresCase: ignoresCase)] else { return nil }
        return entries.first { entry in
            entry.units.count == word.count
                && zip(entry.units, word).allSatisfy { stored, scanned in
                    stored == (ignoresCase ? scanned.asciiLowercased : scanned)
                }
        }?.role
    }

    private static let fnvOffsetBasis: UInt64 = 0xcbf2_9ce4_8422_2325
    private static let fnvPrime: UInt64 = 0x0000_0100_0000_01b3

    private static func hash(_ units: ArraySlice<UInt16>, ignoresCase: Bool) -> UInt64 {
        var hash = fnvOffsetBasis
        for unit in units {
            hash = (hash ^ UInt64(ignoresCase ? unit.asciiLowercased : unit)) &* fnvPrime
        }
        return hash
    }
}

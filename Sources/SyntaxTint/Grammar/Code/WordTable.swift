struct WordRole: Equatable, Sendable {
    let kind: SyntaxTokenKind
    var namesNextWord: SyntaxTokenKind?
}

struct WordTable: Sendable {
    private struct Entry: Sendable {
        let units: [UInt16]
        let role: WordRole
    }

    private let entriesByHash: [UInt64: [Entry]]
    private let ignoresCase: Bool

    init(
        functionNamers: [String] = [], typeNamers: [String] = [], keywordPrefixes: [String] = [], keywords: [String] = [],
        literals: [String] = [],
        types: [String] = [], functions: [String] = [], variables: [String] = [], ignoresCase: Bool = false
    ) {
        let groups: [([String], WordRole)] = [
            (functionNamers, WordRole(kind: .keyword, namesNextWord: .function)),
            (typeNamers, WordRole(kind: .keyword, namesNextWord: .type)),
            (keywordPrefixes, WordRole(kind: .keyword, namesNextWord: .keyword)),
            (keywords, WordRole(kind: .keyword)),
            (literals, WordRole(kind: .literal)),
            (types, WordRole(kind: .type)),
            (functions, WordRole(kind: .function)),
            (variables, WordRole(kind: .variable)),
        ]
        var entriesByHash: [UInt64: [Entry]] = [:]
        var seenWords: Set<String> = []
        for (words, role) in groups {
            for word in words {
                let key = ignoresCase ? word.lowercased() : word
                guard seenWords.insert(key).inserted else { continue }
                let units = key.utf16Units
                entriesByHash[Self.hash(units[...], ignoresCase: ignoresCase), default: []].append(Entry(units: units, role: role))
            }
        }
        self.entriesByHash = entriesByHash
        self.ignoresCase = ignoresCase
    }

    func role(of text: SourceText, in range: Range<Int>) -> WordRole? {
        let word = text.units[range]
        guard let entries = entriesByHash[Self.hash(word, ignoresCase: ignoresCase)] else { return nil }
        return entries.first { entry in
            entry.units.count == word.count
                && zip(entry.units, word).allSatisfy { stored, scanned in
                    stored == (ignoresCase ? scanned.asciiLowercased : scanned)
                }
        }?.role
    }

    private static func hash(_ units: ArraySlice<UInt16>, ignoresCase: Bool) -> UInt64 {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for unit in units {
            hash = (hash ^ UInt64(ignoresCase ? unit.asciiLowercased : unit)) &* 0x0000_0100_0000_01b3
        }
        return hash
    }
}

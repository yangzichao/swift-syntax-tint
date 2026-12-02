extension SyntaxLanguage {
    /// Swift, from `.swift` and `.swiftinterface` files.
    public static let swift = SyntaxLanguage(
        id: "swift", name: "Swift", fileExtensions: ["swift", "swiftinterface"], codeBlockNames: ["swift"],
        interpreters: ["swift"], grammar: .code(.swift))
}

extension CodeGrammar {
    static let swift = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.nestingSlashStar],
        strings: [
            StringDelimiter("#\"\"\"", close: "\"\"\"#", escape: nil, spansLines: true),
            StringDelimiter("#\"", close: "\"#", escape: nil),
            .tripleDoubleQuoted,
            .doubleQuoted,
        ],
        words: WordTable(
            functionNamers: ["func", "macro"],
            typeNamers: ["class", "struct", "enum", "protocol", "extension", "actor", "typealias", "associatedtype"],
            keywords: [
                "any", "as", "async", "await", "borrowing", "break", "case", "catch", "consume", "consuming", "continue",
                "convenience", "default", "defer", "deinit", "didSet", "discard", "do", "dynamic", "each", "else", "fallthrough",
                "fileprivate", "final", "for", "get", "guard", "if", "import", "in", "indirect", "infix", "init", "inout",
                "internal", "is", "isolated", "lazy", "let", "mutating", "nonisolated", "nonmutating", "open", "operator",
                "optional", "override", "package", "postfix", "precedencegroup", "prefix", "private", "public", "repeat",
                "required", "rethrows", "return", "sending", "set", "some", "static", "subscript", "switch", "throw", "throws",
                "try", "unowned", "var", "weak", "where", "while", "willSet",
            ],
            literals: ["true", "false", "nil", "self", "Self", "super"]),
        attributeMarkers: [.word("@"), .word("#")],
        capitalizedWords: .types)
}

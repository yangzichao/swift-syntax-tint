extension SyntaxLanguage {
    /// Rust, from `.rs` files.
    public static let rust = SyntaxLanguage(
        id: "rust", name: "Rust", fileExtensions: ["rs"], codeBlockNames: ["rust", "rs"], grammar: .code(.rust))
}

extension CodeGrammar {
    static let rust = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.nestingSlashStar],
        strings: [
            StringDelimiter("##\"", close: "\"##", escape: nil, spansLines: true, opening: .onlyAfterPrefix(["r", "br", "cr"])),
            StringDelimiter("#\"", close: "\"#", escape: nil, spansLines: true, opening: .onlyAfterPrefix(["r", "br", "cr"])),
            StringDelimiter("\"", escape: nil, spansLines: true, opening: .onlyAfterPrefix(["r", "br", "cr"])),
            StringDelimiter("\"", spansLines: true),
            .characterLiteral,
        ],
        stringPrefixes: ["b", "c", "r", "br", "cr"],
        words: WordTable(
            functionNamers: ["fn"],
            typeNamers: ["struct", "enum", "trait", "type", "union"],
            keywords: [
                "as", "async", "await", "break", "const", "continue", "crate", "dyn", "else", "extern", "for", "if", "impl",
                "in", "let", "loop", "macro_rules", "match", "mod", "move", "mut", "pub", "ref", "return", "static", "unsafe",
                "use", "where", "while", "yield",
            ],
            literals: ["true", "false", "self", "Self", "super"],
            types: [
                "bool", "char", "f32", "f64", "i8", "i16", "i32", "i64", "i128", "isize", "str", "u8", "u16", "u32", "u64",
                "u128", "usize",
            ]),
        attributeMarkers: [.bracketed("#![", close: "]"), .bracketed("#[", close: "]")],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true,
        wordsBeforeExclamationMarkAreFunctions: true)
}

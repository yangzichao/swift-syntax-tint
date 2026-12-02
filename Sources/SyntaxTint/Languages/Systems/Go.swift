extension SyntaxLanguage {
    /// Go, from `.go` files.
    public static let go = SyntaxLanguage(
        id: "go", name: "Go", fileExtensions: ["go"], codeBlockNames: ["go", "golang"], grammar: .code(.go))
}

extension CodeGrammar {
    static let go = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [.doubleQuoted, .backtickRaw, .characterLiteral],
        words: WordTable(
            functionNamers: ["func"],
            typeNamers: ["type"],
            keywords: [
                "break", "case", "chan", "const", "continue", "default", "defer", "else", "fallthrough", "for", "go", "goto",
                "if", "import", "interface", "map", "package", "range", "return", "select", "struct", "switch", "var",
            ],
            literals: ["true", "false", "nil", "iota"],
            types: [
                "any", "bool", "byte", "comparable", "complex64", "complex128", "error", "float32", "float64", "int", "int8",
                "int16", "int32", "int64", "rune", "string", "uint", "uint8", "uint16", "uint32", "uint64", "uintptr",
            ]))
}

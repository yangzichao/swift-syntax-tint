extension SyntaxLanguage {
    /// C, from `.c` files and `.h` headers.
    public static let c = SyntaxLanguage(
        id: "c", name: "C", fileExtensions: ["c", "h"], codeBlockNames: ["c", "h"], grammar: .code(.c))
}

extension CodeGrammar {
    static let c = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [.doubleQuoted, .characterLiteral],
        stringPrefixes: cStringPrefixes,
        words: WordTable(typeNamers: ["struct", "enum", "union"], keywords: cKeywords, literals: cLiterals, types: cTypes),
        upperCaseWordsAreLiterals: true,
        lineLeadingNumberSignStartsDirective: true)

    static let cStringPrefixes: Set<String> = ["L", "u", "U", "u8"]

    static let cKeywords = [
        "_Alignas", "_Alignof", "_Atomic", "_Generic", "_Noreturn", "_Static_assert", "_Thread_local", "alignas", "alignof",
        "auto", "break", "case", "const", "constexpr", "continue", "default", "do", "else", "extern", "for", "goto", "if",
        "inline", "register", "restrict", "return", "sizeof", "static", "static_assert", "switch", "thread_local", "typedef",
        "typeof", "volatile", "while",
    ]

    static let cLiterals = ["true", "false", "NULL", "nullptr"]

    static let cTypes = [
        "_Bool", "_Complex", "bool", "char", "char16_t", "char32_t", "double", "float", "int", "int8_t", "int16_t", "int32_t",
        "int64_t", "intptr_t", "long", "ptrdiff_t", "short", "signed", "size_t", "ssize_t", "uint8_t", "uint16_t", "uint32_t",
        "uint64_t", "uintptr_t", "unsigned", "void", "wchar_t", "FILE", "va_list",
    ]
}

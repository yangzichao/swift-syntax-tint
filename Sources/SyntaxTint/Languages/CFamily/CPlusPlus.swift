extension SyntaxLanguage {
    /// C++, from files such as `.cpp`, `.cc`, and `.hpp`, and C++20 modules.
    public static let cPlusPlus = SyntaxLanguage(
        id: "cpp", name: "C++", fileExtensions: ["cpp", "cc", "cxx", "c++", "hpp", "hh", "hxx", "h++", "ipp", "tpp", "inl", "cppm", "ixx"],
        codeBlockNames: ["cpp", "c++", "cxx", "cc", "hpp"], grammar: .code(.cPlusPlus))
}

extension CodeGrammar {
    static let cPlusPlus = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [
            StringDelimiter("\"(", close: ")\"", escape: nil, spansLines: true, opening: .onlyAfterPrefix(["R", "LR", "uR", "UR", "u8R"])),
            .doubleQuoted,
            .characterLiteral,
        ],
        stringPrefixes: cStringPrefixes.union(["R", "LR", "uR", "UR", "u8R"]),
        words: WordTable(
            typeNamers: ["class", "struct", "enum", "union", "namespace", "concept"],
            keywords: cKeywords + [
                "and", "asm", "catch", "co_await", "co_return", "co_yield", "consteval", "constinit", "const_cast", "decltype",
                "delete", "dynamic_cast", "explicit", "export", "final", "friend", "import", "module", "mutable", "new",
                "noexcept", "not", "operator", "or", "override", "private", "protected", "public", "reinterpret_cast",
                "requires", "static_cast", "template", "throw", "try", "typeid", "typename", "using", "virtual", "xor",
            ],
            literals: cLiterals + ["this"],
            types: cTypes),
        capitalizedWords: .typesUnlessCalled,
        upperCaseWordsAreLiterals: true,
        lineLeadingNumberSignStartsDirective: true)
}

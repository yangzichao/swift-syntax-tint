extension SyntaxLanguage {
    /// C#, from `.cs` files and `.csx` scripts.
    public static let cSharp = SyntaxLanguage(
        id: "csharp", name: "C#", fileExtensions: ["cs", "csx"], codeBlockNames: ["csharp", "cs", "c#"], grammar: .code(.cSharp))
}

extension CodeGrammar {
    static let cSharp = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [
            StringDelimiter("\"\"\"", escape: nil, spansLines: true),
            StringDelimiter("$@\"", close: "\"", escape: nil, spansLines: true),
            StringDelimiter("@$\"", close: "\"", escape: nil, spansLines: true),
            StringDelimiter("@\"", close: "\"", escape: nil, spansLines: true),
            StringDelimiter("$\"", close: "\""),
            .doubleQuoted,
            .characterLiteral,
        ],
        words: WordTable(
            typeNamers: ["class", "struct", "interface", "enum", "record", "namespace", "delegate"],
            keywords: [
                "abstract", "and", "as", "async", "await", "break", "case", "catch", "checked", "const", "continue", "default",
                "do", "dynamic", "else", "event", "explicit", "extern", "file", "finally", "fixed", "for", "foreach", "get",
                "global", "goto", "if", "implicit", "in", "init", "internal", "is", "lock", "nameof", "new", "not", "operator",
                "or", "out", "override", "params", "partial", "private", "protected", "public", "readonly", "ref", "required",
                "return", "scoped", "sealed", "set", "sizeof", "stackalloc", "static", "switch", "throw", "try", "typeof",
                "unchecked", "unsafe", "using", "value", "var", "virtual", "volatile", "when", "where", "while", "with", "yield",
            ],
            literals: ["true", "false", "null", "this", "base"],
            types: [
                "bool", "byte", "char", "decimal", "double", "float", "int", "long", "nint", "nuint", "object", "sbyte", "short",
                "string", "uint", "ulong", "ushort", "void",
            ]),
        capitalizedWords: .typesUnlessCalled,
        upperCaseWordsAreLiterals: true,
        lineLeadingNumberSignStartsDirective: true)
}

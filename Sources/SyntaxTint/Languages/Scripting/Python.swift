extension SyntaxLanguage {
    /// Python, from files such as `.py` and `.pyi`, and Bazel and Starlark builds.
    public static let python = SyntaxLanguage(
        id: "python", name: "Python", fileExtensions: ["py", "pyi", "pyw", "pyx", "gyp", "gypi", "bzl", "star"],
        fileNames: ["BUILD", "BUILD.bazel", "WORKSPACE", "SConstruct", "SConscript"],
        codeBlockNames: ["python", "py", "python3", "py3", "starlark", "bazel"], interpreters: ["python", "pypy", "uv"],
        grammar: .code(.python))
}

extension CodeGrammar {
    static let python = CodeGrammar(
        lineComments: [.numberSign],
        strings: [.tripleDoubleQuoted, .tripleSingleQuoted, .doubleQuoted, .singleQuoted],
        stringPrefixes: ["r", "u", "f", "b", "t", "rb", "br", "fr", "rf", "tr", "rt"],
        stringPrefixesIgnoreCase: true,
        words: WordTable(
            functionNamers: ["def"],
            typeNamers: ["class"],
            keywords: [
                "and", "as", "assert", "async", "await", "break", "case", "continue", "del", "elif", "else", "except",
                "finally", "for", "from", "global", "if", "import", "in", "is", "lambda", "match", "nonlocal", "not", "or",
                "pass", "raise", "return", "try", "while", "with", "yield",
            ],
            literals: ["True", "False", "None", "self", "cls", "NotImplemented", "Ellipsis"],
            types: [
                "bool", "bytearray", "bytes", "complex", "dict", "float", "frozenset", "int", "list", "object", "set", "str", "tuple",
                "type",
            ]),
        attributeMarkers: [.word("@", allowsDots: true)],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)
}

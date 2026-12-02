extension SyntaxLanguage {
    /// Makefiles, such as `Makefile`, `GNUmakefile`, and `.mk` files.
    public static let makefile = SyntaxLanguage(
        id: "makefile", name: "Makefile", fileExtensions: ["mk", "mak", "make"], fileNames: ["Makefile", "makefile", "GNUmakefile"],
        codeBlockNames: ["makefile", "make", "mk"], interpreters: ["make"], grammar: .code(.makefile))
}

extension CodeGrammar {
    static let makefile = CodeGrammar(
        lineComments: [.numberSign],
        strings: [.doubleQuoted, .singleQuoted],
        words: WordTable(keywords: [
            "define", "else", "endef", "endif", "export", "ifdef", "ifeq", "ifndef", "ifneq", "include", "override", "private",
            "sinclude", "undefine", "unexport", "vpath",
        ]),
        variableMarkers: [.braced("$(", close: ")"), .braced("${", close: "}"), .special("$", "@<^?*%+|$")],
        wordsBeforeParenthesisAreFunctions: false,
        lineLeadingKeys: .beforeEquals(allowsSpaces: true, leadingKeyword: "export"),
        lineLeadingTargetsAreFunctions: true)
}

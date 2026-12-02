extension SyntaxLanguage {
    /// INI-style settings, from files such as `.ini`, `.cfg`, `.properties`, `.editorconfig`, and `.gitconfig`.
    public static let ini = SyntaxLanguage(
        id: "ini", name: "INI", fileExtensions: ["ini", "cfg", "conf", "properties", "editorconfig", "gitconfig", "desktop", "service"],
        fileNames: [".editorconfig", ".gitconfig", ".gitmodules", ".npmrc", ".pypirc", ".flake8", "setup.cfg", "tox.ini"],
        codeBlockNames: ["ini", "cfg", "conf", "properties", "editorconfig", "gitconfig", "systemd"], grammar: .code(.ini))
}

extension CodeGrammar {
    static let ini = CodeGrammar(
        lineComments: [LineCommentMarker(";", start: .afterSpace), .numberSignAfterSpace],
        strings: [.doubleQuoted],
        words: WordTable(literals: ["true", "false", "yes", "no", "on", "off"], ignoresCase: true),
        wordsBeforeParenthesisAreFunctions: false,
        numbersAreWholeScalars: true,
        lineLeadingKeys: .beforeEquals(allowsSpaces: true, leadingKeyword: nil),
        lineLeadingSectionsAreTypes: true)
}

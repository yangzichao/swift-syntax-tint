extension SyntaxLanguage {
    /// Shell scripts, from files such as `.sh`, `.bash`, and `.zsh`, and shell startup files such as `.zshrc`.
    public static let shell = SyntaxLanguage(
        id: "shell", name: "Shell", fileExtensions: ["sh", "bash", "zsh", "ksh", "fish", "command", "tool"],
        fileNames: [
            ".bashrc", ".bash_profile", ".bash_login", ".bash_logout", ".profile", ".zshrc", ".zshenv", ".zprofile", ".zlogin",
            ".zlogout", ".kshrc", "PKGBUILD", "APKBUILD",
        ],
        codeBlockNames: ["shell", "sh", "bash", "zsh", "ksh", "fish", "console", "terminal", "shellscript", "shell-session"],
        interpreters: ["sh", "bash", "zsh", "ksh", "dash", "ash", "fish"], grammar: .code(.shell))
}

extension CodeGrammar {
    static let shell = CodeGrammar(
        lineComments: [.shellNumberSign],
        strings: [
            StringDelimiter("$'", close: "'"),
            StringDelimiter("\"", spansLines: true),
            StringDelimiter("'", escape: nil, spansLines: true),
            StringDelimiter("`", spansLines: true),
        ],
        words: WordTable(
            functionNamers: ["function"],
            keywords: [
                "alias", "break", "case", "continue", "coproc", "declare", "do", "done", "elif", "else", "esac", "eval", "exec",
                "exit", "export", "fi", "for", "if", "in", "local", "readonly", "return", "select", "set", "shift", "source",
                "then", "time", "trap", "typeset", "unset", "until", "wait", "while",
            ],
            literals: ["true", "false"]),
        variableMarkers: [.braced("${", close: "}"), .special("$", "@*#?$!-0123456789"), .word("$")],
        extraUnitsAnywhereInWord: [.hyphen],
        lineLeadingKeys: .beforeEquals(allowsSpaces: false, leadingKeyword: "export"))
}

extension SyntaxLanguage {
    /// Lua, from `.lua` and Luau files.
    public static let lua = SyntaxLanguage(
        id: "lua", name: "Lua", fileExtensions: ["lua", "luau", "rockspec"], codeBlockNames: ["lua", "luau"],
        interpreters: ["lua", "luajit"], grammar: .code(.lua))
}

extension CodeGrammar {
    static let lua = CodeGrammar(
        lineComments: [.doubleHyphen],
        blockComments: [BlockCommentDelimiter("--[[", "]]")],
        strings: [.doubleQuoted, .singleQuoted, StringDelimiter("[[", close: "]]", escape: nil, spansLines: true)],
        words: WordTable(
            functionNamers: ["function"],
            keywords: [
                "and", "break", "do", "else", "elseif", "end", "for", "goto", "if", "in", "local", "not", "or", "repeat",
                "return", "then", "until", "while",
            ],
            literals: ["true", "false", "nil", "self"]))
}

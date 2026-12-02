extension SyntaxLanguage {
    /// Ruby, from files such as `.rb` and `.gemspec`, and files such as `Gemfile`, `Podfile`, and `Fastfile`.
    public static let ruby = SyntaxLanguage(
        id: "ruby", name: "Ruby", fileExtensions: ["rb", "rake", "gemspec", "ru", "erb", "rbs", "podspec", "jbuilder"],
        fileNames: ["Gemfile", "Rakefile", "Podfile", "Fastfile", "Appfile", "Brewfile", "Vagrantfile", "Guardfile", "Dangerfile"],
        codeBlockNames: ["ruby", "rb"], interpreters: ["ruby", "jruby", "rake"], grammar: .code(.ruby))
}

extension CodeGrammar {
    static let ruby = CodeGrammar(
        lineComments: [.numberSign],
        blockComments: [BlockCommentDelimiter("=begin", "=end")],
        strings: [.doubleQuoted, .singleQuoted, StringDelimiter("`", spansLines: true)],
        words: WordTable(
            functionNamers: ["def"],
            typeNamers: ["class", "module"],
            keywords: [
                "alias", "and", "attr_accessor", "attr_reader", "attr_writer", "begin", "break", "case", "defined?", "do",
                "else", "elsif", "end", "ensure", "extend", "for", "if", "in", "include", "next", "not", "or", "prepend",
                "private", "protected", "public", "raise", "redo", "require", "require_relative", "rescue", "retry", "return",
                "then", "undef", "unless", "until", "when", "while", "yield",
            ],
            literals: ["true", "false", "nil", "self", "super", "__FILE__", "__LINE__", "__method__"]),
        variableMarkers: [.word("@@"), .word("@"), .word("$")],
        symbolMarker: .colon,
        extraUnitsAfterWordStart: [.questionMark, .exclamationMark],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true,
        wordsBeforeColonAreKeys: true)
}

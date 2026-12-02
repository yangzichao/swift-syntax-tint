extension SyntaxLanguage {
    /// PHP, from files such as `.php` and `.phtml`.
    public static let php = SyntaxLanguage(
        id: "php", name: "PHP", fileExtensions: ["php", "phtml", "php3", "php4", "php5", "phps"], codeBlockNames: ["php"],
        interpreters: ["php"], grammar: .code(.php))
}

extension CodeGrammar {
    static let php = CodeGrammar(
        lineComments: [.doubleSlash, .numberSign],
        blockComments: [.slashStar],
        strings: [.doubleQuoted, .singleQuoted],
        words: WordTable(
            functionNamers: ["function", "fn"],
            typeNamers: ["class", "interface", "trait", "enum"],
            keywords: [
                "abstract", "and", "array", "as", "break", "callable", "case", "catch", "clone", "const", "continue", "declare",
                "default", "do", "echo", "else", "elseif", "empty", "enddeclare", "endfor", "endforeach", "endif", "endswitch",
                "endwhile", "extends", "final", "finally", "for", "foreach", "global", "goto", "if", "implements", "include",
                "include_once", "instanceof", "insteadof", "isset", "list", "match", "namespace", "new", "or", "print",
                "private", "protected", "public", "readonly", "require", "require_once", "return", "static", "switch", "throw",
                "try", "unset", "use", "var", "while", "xor", "yield",
            ],
            literals: ["true", "false", "null", "self", "parent"],
            types: ["bool", "float", "int", "iterable", "mixed", "never", "object", "string", "void"],
            ignoresCase: true),
        attributeMarkers: [.word("<?")],
        variableMarkers: [.word("$")],
        capitalizedWords: .types,
        upperCaseWordsAreLiterals: true)
}

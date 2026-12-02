extension SyntaxLanguage {
    /// Every language the highlighter knows, in the order detection tries them when two claim the same name.
    public static let all: [SyntaxLanguage] = [
        .swift, .objectiveC, .c, .cPlusPlus, .cSharp, .java, .kotlin, .scala, .groovy, .go, .rust, .javaScript, .typeScript,
        .dart, .html, .css, .scss, .less, .graphQL, .python, .ruby, .php, .lua, .shell, .sql, .json, .yaml, .toml, .ini,
        .dotEnv, .protocolBuffers, .xml, .makefile, .dockerfile,
    ]
}

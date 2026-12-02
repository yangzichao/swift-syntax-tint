extension SyntaxLanguage {
    /// Dockerfiles and Containerfiles, including names such as `Dockerfile.dev`.
    public static let dockerfile = SyntaxLanguage(
        id: "dockerfile", name: "Dockerfile", fileExtensions: ["dockerfile", "containerfile"],
        fileNames: ["Dockerfile", "Containerfile"], fileNamePrefixes: ["Dockerfile.", "Containerfile."],
        codeBlockNames: ["dockerfile", "docker", "containerfile"], grammar: .code(.dockerfile))
}

extension CodeGrammar {
    static let dockerfile = CodeGrammar(
        lineComments: [.numberSignAfterSpace],
        strings: [.doubleQuoted, .singleQuoted],
        words: WordTable(
            keywordPrefixes: ["ONBUILD"],
            keywords: [
                "ADD", "ARG", "CMD", "COPY", "ENTRYPOINT", "ENV", "EXPOSE", "FROM", "HEALTHCHECK", "LABEL", "MAINTAINER",
                "RUN", "SHELL", "STOPSIGNAL", "USER", "VOLUME", "WORKDIR",
            ],
            ignoresCase: true),
        variableMarkers: [.braced("${", close: "}"), .word("$")],
        wordsBeforeParenthesisAreFunctions: false,
        keywordsOnlyAtLineStart: true)
}

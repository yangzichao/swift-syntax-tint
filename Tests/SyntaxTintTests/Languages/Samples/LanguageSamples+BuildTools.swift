import SyntaxTint

extension LanguageSample {
    static let buildToolsSamples: [Self] = [
        Self(
            language: .makefile,
            source: """
                PREFIX ?= /usr/local
                .PHONY: install
                install: build ## copy files
                \tinstall -m 755 $(BIN) $(PREFIX)/bin/$@
                """,
            expected: [
                "key PREFIX",
                "function .PHONY",
                "function install",
                "comment ## copy files",
                "number 755",
                "variable $(BIN)",
                "variable $(PREFIX)",
                "variable $@",
            ]),
        Self(
            language: .dockerfile,
            source: """
                FROM swift:6.0 AS build
                ARG CONFIG=release
                RUN swift build -c ${CONFIG} && echo "done"
                """,
            expected: [
                "keyword FROM",
                "number 6.0",
                "keyword ARG",
                "keyword RUN",
                "variable ${CONFIG}",
                "string \"done\"",
            ]),
    ]
}

import SyntaxTint

extension LanguageSample {
    static let scriptingSamples: [Self] = [
        Self(
            language: .python,
            source: """
                @dataclass
                class Card(Base):
                    title: str = f"card {1}"
                    def show(self) -> None:
                        return print(self.title, MAX_COUNT, True)  # c
                """,
            expected: [
                "attribute @dataclass",
                "keyword class",
                "type Card",
                "type Base",
                "type str",
                "string f\"card {1}\"",
                "keyword def",
                "function show",
                "literal self",
                "literal None",
                "keyword return",
                "function print",
                "literal self",
                "literal MAX_COUNT",
                "literal True",
                "comment # c",
            ]),
        Self(
            language: .ruby,
            source: """
                class Card < Base
                  attr_reader :title
                  def show?(user = nil) = @title.present? && user&.admin?
                end
                """,
            expected: [
                "keyword class",
                "type Card",
                "type Base",
                "keyword attr_reader",
                "literal :title",
                "keyword def",
                "function show?",
                "literal nil",
                "variable @title",
                "keyword end",
            ]),
        Self(
            language: .php,
            source: """
                <?php
                namespace App;
                final class Card { public function show(string $title): ?string { return $this->title ?? NULL; } }
                """,
            expected: [
                "attribute <?php",
                "keyword namespace",
                "type App",
                "keyword final",
                "keyword class",
                "type Card",
                "keyword public",
                "keyword function",
                "function show",
                "type string",
                "variable $title",
                "type string",
                "keyword return",
                "variable $this",
                "literal NULL",
            ]),
        Self(
            language: .lua,
            source: """
                local function show(card) --[[ block ]]
                  return card.title or "none" -- c
                end
                """,
            expected: [
                "keyword local",
                "keyword function",
                "function show",
                "comment --[[ block ]]",
                "keyword return",
                "keyword or",
                "string \"none\"",
                "comment -- c",
                "keyword end",
            ]),
        Self(
            language: .shell,
            source: """
                #!/bin/bash
                set -euo pipefail
                for file in "$@"; do
                  [[ -f $file ]] && echo "${file%.txt}" | tr a-z A-Z # upper
                done
                """,
            expected: [
                "comment #!/bin/bash",
                "keyword set",
                "keyword for",
                "keyword in",
                "string \"$@\"",
                "keyword do",
                "variable $file",
                "string \"${file%.txt}\"",
                "comment # upper",
                "keyword done",
            ]),
    ]
}

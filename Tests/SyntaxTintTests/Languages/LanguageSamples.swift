import SyntaxTint
import Testing

struct LanguageSample: CustomTestStringConvertible, Sendable {
    let language: SyntaxLanguage
    let source: String
    let expected: [String]

    var testDescription: String { language.id }

    static let all: [LanguageSample] = [
        LanguageSample(
            language: .swift,
            source: """
                import SwiftUI
                @MainActor struct Card: View {
                    let title = "Hi" // c
                    var body: some View { Text(title).padding(8) }
                }
                """,
            expected: [
                "keyword import",
                "type SwiftUI",
                "attribute @MainActor",
                "keyword struct",
                "type Card",
                "type View",
                "keyword let",
                "string \"Hi\"",
                "comment // c",
                "keyword var",
                "keyword some",
                "type View",
                "type Text",
                "function padding",
                "number 8",
            ]),
        LanguageSample(
            language: .objectiveC,
            source: """
                #import <Foundation/Foundation.h>
                @interface Card : NSObject
                @property (nonatomic, copy) NSString *title;
                - (void)show { NSLog(@"%@", self.title); return YES; }
                @end
                """,
            expected: [
                "attribute #import",
                "string <Foundation/Foundation.h>",
                "keyword @interface",
                "type Card",
                "type NSObject",
                "keyword @property",
                "keyword nonatomic",
                "keyword copy",
                "type NSString",
                "type void",
                "function NSLog",
                "string @\"%@\"",
                "literal self",
                "keyword return",
                "literal YES",
                "keyword @end",
            ]),
        LanguageSample(
            language: .c,
            source: """
                #include "card.h"
                typedef struct card { int count; } card_t;
                static const char *name = "c"; /* note */
                int main(void) { return printf("%d\\n", MAX_COUNT) > 0 ? 'y' : NULL; }
                """,
            expected: [
                "attribute #include",
                "string \"card.h\"",
                "keyword typedef",
                "keyword struct",
                "type card",
                "type int",
                "keyword static",
                "keyword const",
                "type char",
                "string \"c\"",
                "comment /* note */",
                "type int",
                "function main",
                "type void",
                "keyword return",
                "function printf",
                "string \"%d\\n\"",
                "literal MAX_COUNT",
                "number 0",
                "string \'y\'",
                "literal NULL",
            ]),
        LanguageSample(
            language: .cPlusPlus,
            source: """
                namespace ui {
                template <typename T> class Box final {
                    std::vector<T> items;
                    auto Size() const noexcept -> size_t { return items.size(); }
                };
                }
                """,
            expected: [
                "keyword namespace",
                "type ui",
                "keyword template",
                "keyword typename",
                "type T",
                "keyword class",
                "type Box",
                "keyword final",
                "type T",
                "keyword auto",
                "function Size",
                "keyword const",
                "keyword noexcept",
                "type size_t",
                "keyword return",
                "function size",
            ]),
        LanguageSample(
            language: .cSharp,
            source: """
                #region Cards
                public sealed record Card(string Title) {
                    public async Task<int> CountAsync() => await Db.CountAsync($"{Title}", @"C:\\x");
                }
                """,
            expected: [
                "attribute #region",
                "type Cards",
                "keyword public",
                "keyword sealed",
                "keyword record",
                "type Card",
                "type string",
                "type Title",
                "keyword public",
                "keyword async",
                "type Task",
                "type int",
                "function CountAsync",
                "keyword await",
                "type Db",
                "function CountAsync",
                "string $\"{Title}\"",
                "string @\"C:\\x\"",
            ]),
        LanguageSample(
            language: .java,
            source: """
                @Override
                public final class Card extends Base implements Runnable {
                    private static final int MAX = 0x10;
                    public void run() { System.out.println("hi" + 'c'); }
                }
                """,
            expected: [
                "attribute @Override",
                "keyword public",
                "keyword final",
                "keyword class",
                "type Card",
                "keyword extends",
                "type Base",
                "keyword implements",
                "type Runnable",
                "keyword private",
                "keyword static",
                "keyword final",
                "type int",
                "literal MAX",
                "number 0x10",
                "keyword public",
                "type void",
                "function run",
                "type System",
                "function println",
                "string \"hi\"",
                "string \'c\'",
            ]),
        LanguageSample(
            language: .kotlin,
            source: """
                @JvmInline value class Id(val raw: Long)
                suspend fun load(id: Id): Card? = repository.find(id) ?: null
                val text = \"\"\"raw $id\"\"\"
                """,
            expected: [
                "attribute @JvmInline",
                "keyword value",
                "keyword class",
                "type Id",
                "keyword val",
                "type Long",
                "keyword suspend",
                "keyword fun",
                "function load",
                "type Id",
                "type Card",
                "function find",
                "literal null",
                "keyword val",
                "string \"\"\"raw $id\"\"\"",
            ]),
        LanguageSample(
            language: .scala,
            source: """
                case class Card(title: String) extends Base
                object Cards { def show(card: Card): String = s"Card ${card.title}" }
                """,
            expected: [
                "keyword case",
                "keyword class",
                "type Card",
                "type String",
                "keyword extends",
                "type Base",
                "keyword object",
                "type Cards",
                "keyword def",
                "function show",
                "type Card",
                "type String",
                "string s\"Card ${card.title}\"",
            ]),
        LanguageSample(
            language: .groovy,
            source: """
                plugins { id 'java' }
                def greet(String name) { println "Hello ${name}" }
                """,
            expected: [
                "string \'java\'",
                "keyword def",
                "function greet",
                "type String",
                "string \"Hello ${name}\"",
            ]),
        LanguageSample(
            language: .go,
            source: """
                package cards
                type Card struct { Title string `json:"title"` }
                func (c *Card) Show() error { return fmt.Errorf("card %q", c.Title) }
                """,
            expected: [
                "keyword package",
                "keyword type",
                "type Card",
                "keyword struct",
                "type string",
                "string `json:\"title\"`",
                "keyword func",
                "function Show",
                "type error",
                "keyword return",
                "function Errorf",
                "string \"card %q\"",
            ]),
        LanguageSample(
            language: .rust,
            source: """
                #[derive(Debug)]
                pub struct Card<'a> { title: &'a str }
                impl Card<'_> { pub fn show(&self) -> Option<u32> { println!("{}", self.title); Some(1) } }
                """,
            expected: [
                "attribute #[derive(Debug)]",
                "keyword pub",
                "keyword struct",
                "type Card",
                "type str",
                "keyword impl",
                "type Card",
                "keyword pub",
                "keyword fn",
                "function show",
                "literal self",
                "type Option",
                "type u32",
                "function println",
                "string \"{}\"",
                "literal self",
                "type Some",
                "number 1",
            ]),
        LanguageSample(
            language: .javaScript,
            source: """
                import { load } from "./cards.js";
                export async function show(card) {
                  const el = document.querySelector(`#${card.id}`);
                  return el?.dataset.title ?? null; // fallback
                }
                """,
            expected: [
                "keyword import",
                "keyword from",
                "string \"./cards.js\"",
                "keyword export",
                "keyword async",
                "keyword function",
                "function show",
                "keyword const",
                "function querySelector",
                "string `#${card.id}`",
                "keyword return",
                "literal null",
                "comment // fallback",
            ]),
        LanguageSample(
            language: .typeScript,
            source: """
                interface Card { title: string; count?: number }
                type Id = `card-${number}`;
                export const show = (card: Card): void => console.log(card.title as unknown);
                """,
            expected: [
                "keyword interface",
                "type Card",
                "type string",
                "type number",
                "keyword type",
                "type Id",
                "string `card-${number}`",
                "keyword export",
                "keyword const",
                "type Card",
                "keyword void",
                "function log",
                "keyword as",
                "type unknown",
            ]),
        LanguageSample(
            language: .dart,
            source: """
                @immutable
                class Card extends StatelessWidget {
                  final String title = r'raw\\n';
                  Widget build(BuildContext context) => Text(title);
                }
                """,
            expected: [
                "attribute @immutable",
                "keyword class",
                "type Card",
                "keyword extends",
                "type StatelessWidget",
                "keyword final",
                "type String",
                "string r\'raw\\n\'",
                "type Widget",
                "function build",
                "type BuildContext",
                "type Text",
            ]),
        LanguageSample(
            language: .html,
            source: """
                <!DOCTYPE html>
                <div class="card" hidden><!-- c --><b>&nbsp;Hi</b></div>
                <script>let n = 1;</script>
                """,
            expected: [
                "keyword DOCTYPE",
                "tag div",
                "key class",
                "string \"card\"",
                "key hidden",
                "comment <!-- c -->",
                "tag b",
                "literal &nbsp;",
                "tag b",
                "tag div",
                "tag script",
                "keyword let",
                "number 1",
                "tag script",
            ]),
        LanguageSample(
            language: .css,
            source: """
                .card > h1:first-child { color: rgb(0 0 0 / 50%); }
                @supports (display: grid) { #main { display: grid; } }
                """,
            expected: [
                "type .card",
                "tag h1",
                "keyword :first-child",
                "key color",
                "function rgb",
                "number 0",
                "number 0",
                "number 0",
                "number 50%",
                "keyword @supports",
                "key display",
                "literal grid",
                "type #main",
                "key display",
                "literal grid",
            ]),
        LanguageSample(
            language: .scss,
            source: """
                @use "theme";
                $radius: 4px !default;
                .card { border-radius: $radius; &__title { @extend %heading; } }
                """,
            expected: [
                "keyword @use",
                "string \"theme\"",
                "variable $radius",
                "number 4px",
                "keyword !default",
                "type .card",
                "key border-radius",
                "variable $radius",
                "type __title",
                "keyword @extend",
                "type %heading",
            ]),
        LanguageSample(
            language: .less,
            source: """
                @gap: 8px;
                .card { padding: @gap; .mixin(); }
                """,
            expected: [
                "variable @gap",
                "number 8px",
                "type .card",
                "key padding",
                "variable @gap",
                "type .mixin",
            ]),
        LanguageSample(
            language: .graphQL,
            source: """
                query GetCard($id: ID!) { card(id: $id) @include(if: true) { title } }
                type Card implements Node { id: ID! }
                """,
            expected: [
                "keyword query",
                "function GetCard",
                "variable $id",
                "type ID",
                "function card",
                "key id",
                "variable $id",
                "attribute @include",
                "key if",
                "literal true",
                "keyword type",
                "type Card",
                "keyword implements",
                "type Node",
                "key id",
                "type ID",
            ]),
        LanguageSample(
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
        LanguageSample(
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
        LanguageSample(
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
        LanguageSample(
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
        LanguageSample(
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
        LanguageSample(
            language: .sql,
            source: """
                CREATE TABLE cards (id INTEGER PRIMARY KEY, title TEXT NOT NULL);
                SELECT count(*) FROM cards WHERE title LIKE 'a%'; -- c
                """,
            expected: [
                "keyword CREATE",
                "keyword TABLE",
                "type INTEGER",
                "keyword PRIMARY",
                "keyword KEY",
                "type TEXT",
                "keyword NOT",
                "literal NULL",
                "keyword SELECT",
                "function count",
                "keyword FROM",
                "keyword WHERE",
                "keyword LIKE",
                "string \'a%\'",
                "comment -- c",
            ]),
        LanguageSample(
            language: .json,
            source: """
                { "title": "card", "count": 2, "tags": [true, null], "price": -1.5e3 }
                """,
            expected: [
                "key \"title\"",
                "string \"card\"",
                "key \"count\"",
                "number 2",
                "key \"tags\"",
                "literal true",
                "literal null",
                "key \"price\"",
                "number -1.5e3",
            ]),
        LanguageSample(
            language: .yaml,
            source: """
                on:
                  push:
                    branches: [main]
                jobs:
                  test:
                    runs-on: macos-15
                    steps:
                      - uses: actions/checkout@v4
                      - run: |
                          make verify
                """,
            expected: [
                "key on",
                "key push",
                "key branches",
                "key jobs",
                "key test",
                "key runs-on",
                "key steps",
                "key uses",
                "key run",
                "string           make verify",
            ]),
        LanguageSample(
            language: .toml,
            source: """
                [dependencies]
                serde = { version = "1.0", features = ["derive"] }
                edition = '2021' # pinned
                """,
            expected: [
                "type [dependencies]",
                "key serde",
                "key version",
                "string \"1.0\"",
                "key features",
                "string \"derive\"",
                "key edition",
                "string \'2021\'",
                "comment # pinned",
            ]),
        LanguageSample(
            language: .ini,
            source: """
                [user]
                  name = Card Bot
                  email = "bot@example.com"
                """,
            expected: [
                "type [user]",
                "key name",
                "key email",
                "string \"bot@example.com\"",
            ]),
        LanguageSample(
            language: .dotEnv,
            source: """
                # local
                DATABASE_URL="postgres://localhost/${DB_NAME}"
                DEBUG=true
                """,
            expected: [
                "comment # local",
                "key DATABASE_URL",
                "string \"postgres://localhost/${DB_NAME}\"",
                "key DEBUG",
            ]),
        LanguageSample(
            language: .protocolBuffers,
            source: """
                syntax = "proto3";
                message Card { string title = 1; repeated int32 counts = 2; }
                service Cards { rpc Show(Card) returns (Card); }
                """,
            expected: [
                "keyword syntax",
                "string \"proto3\"",
                "keyword message",
                "type Card",
                "type string",
                "number 1",
                "keyword repeated",
                "type int32",
                "number 2",
                "keyword service",
                "type Cards",
                "keyword rpc",
                "function Show",
                "type Card",
                "keyword returns",
                "type Card",
            ]),
        LanguageSample(
            language: .xml,
            source: """
                <?xml version="1.0" encoding="UTF-8"?>
                <plist version="1.0"><dict><key>Name</key><string>Card</string></dict></plist>
                """,
            expected: [
                "attribute <?xml version=\"1.0\" encoding=\"UTF-8\"?>",
                "tag plist",
                "key version",
                "string \"1.0\"",
                "tag dict",
                "tag key",
                "tag key",
                "tag string",
                "tag string",
                "tag dict",
                "tag plist",
            ]),
        LanguageSample(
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
        LanguageSample(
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

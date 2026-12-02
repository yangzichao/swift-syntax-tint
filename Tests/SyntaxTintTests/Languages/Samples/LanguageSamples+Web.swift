import SyntaxTint

extension LanguageSample {
    static let webSamples: [Self] = [
        Self(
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
        Self(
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
        Self(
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
        Self(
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
        Self(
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
        Self(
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
        Self(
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
        Self(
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
    ]
}

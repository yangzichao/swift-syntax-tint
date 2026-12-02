# swift-syntax-tint

A syntax highlighter in pure Swift. It finds the comments, strings, numbers, keywords, types, and other tokens in source text, so you can color them in an `NSTextView`, a `UITextView`, or SwiftUI `Text`.

- No dependencies, no regular expressions, no JavaScript runtime.
- One pass over the text, in time proportional to its length.
- Token ranges are `NSRange` in UTF-16 units, ready for `NSAttributedString`.
- 34 languages, found by file name, extension, `#!` line, or Markdown code block info string.

It is a lexical highlighter: it reads tokens, not syntax trees. It doesn't know that a name refers to a type declared elsewhere, and it colors a template string's `${...}` as part of the string.

## Install

```swift
dependencies: [
    .package(url: "https://github.com/yangzichao/swift-syntax-tint.git", from: "0.2.0"),
],
targets: [
    .target(name: "App", dependencies: [.product(name: "SyntaxTint", package: "swift-syntax-tint")]),
]
```

Swift 6.0 or later; macOS 13, iOS 16, tvOS 16, watchOS 9, or visionOS 1.

## Use

```swift
import AppKit
import SyntaxTint

func highlighted(_ source: String, fileName: String) -> NSAttributedString {
    let text = NSMutableAttributedString(string: source, attributes: [.foregroundColor: NSColor.labelColor])
    let firstLine = source.prefix { $0 != "\n" }
    guard let language = SyntaxLanguage.forFile(named: fileName, firstLine: String(firstLine)) else { return text }
    for token in language.tokens(in: source) {
        text.addAttribute(.foregroundColor, value: color(for: token.kind), range: token.range)
    }
    return text
}

func color(for kind: SyntaxTokenKind) -> NSColor {
    switch kind {
    case .comment: .systemGray
    case .string: .systemRed
    case .number, .literal: .systemPurple
    case .keyword: .systemPink
    case .type: .systemTeal
    case .function: .systemBlue
    case .attribute: .systemBrown
    case .tag: .systemIndigo
    case .key, .variable: .systemOrange
    }
}
```

For a Markdown code block, use `SyntaxLanguage.forCodeBlock(info: "swift")`. You can also name a language directly, as in `SyntaxLanguage.rust`. `SyntaxLanguage.all` lists every language.

## Token kinds

| Kind | Examples |
| --- | --- |
| `comment` | `// note`, `/* block */`, `# note`, `<!-- note -->` |
| `string` | `"text"`, `'c'`, `f"{x}"`, a YAML block scalar |
| `number` | `42`, `0xFF`, `2.5e-3`, `16px`, `#fff` |
| `literal` | `true`, `nil`, `None`, `MAX_SIZE`, `:symbol`, `&amp;` |
| `keyword` | `func`, `return`, `SELECT`, `@media`, `!important` |
| `type` | `String`, the name after `class`, `.card`, `[section]` |
| `function` | the name after `func` or `def`, a name before `(`, `println!` |
| `attribute` | `@MainActor`, `#[derive(Debug)]`, `#include`, `<?xml ?>` |
| `tag` | `div` in `<div>`, `h1` in a CSS selector |
| `key` | `name:` in YAML, `"name":` in JSON, `color` in CSS, `href` |
| `variable` | `$HOME`, `${PATH}`, `@name` in Ruby, `$gap` in SCSS |

## Languages

C, C#, C++, CSS, Dart, Dockerfile, dotenv, Go, GraphQL, Groovy, HTML (with Vue and Svelte), INI, Java, JavaScript, JSON, Kotlin, Less, Lua, Makefile, Objective-C, PHP, Protocol Buffers, Python, Ruby, Rust, Scala, SCSS, Shell, SQL, Swift, TOML, TypeScript, XML (with plists and storyboards), and YAML.

HTML colors the content of `<script>` and `<style>` with JavaScript and CSS, or with TypeScript, SCSS, or Less when the element's `lang` attribute names one.

## Develop

```sh
make verify
```

`make verify` needs [SwiftLint](https://github.com/realm/SwiftLint) and [Periphery](https://github.com/peripheryapp/periphery). It runs, in order:

- `swift format lint --strict`, then SwiftLint with every opt-in rule on, except those that fight `swift format`'s layout or the code's style.
- SwiftLint's analyzer rules, such as `unused_import`, from a full compiler log.
- A build and the tests with warnings as errors, strict memory safety, explicit `Sendable` on public types, and the upcoming Swift features turned on.
  The scanning speed test runs alone afterwards, so the other tests running in parallel don't slow it down.
- The tests again under Address, Undefined Behavior, and Thread Sanitizer.
- DocC over the public API, with warnings as errors.
- A check that the public API still works for code written against the latest tag.
- Periphery, for unused code.
- The same build, analyzer, and Periphery checks for the mutation testing tool in `Tools/MutationTesting`.

The tests include properties checked on random input, which shrinks to a smallest failing case: tokens are ordered,
non-empty, and whole characters; `\r\n` line breaks color the same text as `\n`; comments, strings, and numbers built
from each language's own delimiters keep their colors in any order; and a sample twice colors as the sample twice. A
mutational fuzzer checks the same properties, plus scanning time against each language's sample. Both run briefly in
`make test`; run them longer with:

```sh
make properties PROPERTY_SCALE=50
make fuzz FUZZ_SECONDS=60
```

A failure prints its seed. Rerun it with `SEED=<seed>`.

Mutation testing changes the library one place at a time, such as `<` to `<=`, a flipped `true`, or a removed call, and
checks that some test fails:

```sh
make mutation-test
```

On 0.2.0 it took 42 minutes with two workers on an M4 Max. Of 1,225 changes, 154 didn't compile, and the tests caught
1,002 of the rest. It lists the changes no test caught in `.build/mutation-testing/report.md`. Pass `MUTATION_ARGS="--only CodeScanner"` to test one part, or
`MUTATION_ARGS="--survivors-of .build/mutation-testing/report.json --report-name recheck"` to retry only those that
survived.

A mutant counts as caught when a test fails, or when the tests run longer than 1.5 times their time on the unchanged
library plus 5 seconds, as Stryker sets its timeout. The slow tests also check scanning time, which a busy machine can
push past its limit, so when they fail they run once more and the second run decides. The first run's log is kept in
`.build/mutation-testing/report-unconfirmed-failures`.

## License

MIT. See [LICENSE](LICENSE).

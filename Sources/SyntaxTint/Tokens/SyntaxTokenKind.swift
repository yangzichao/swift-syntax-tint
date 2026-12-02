/// What a token is, so a theme can choose its color.
public enum SyntaxTokenKind: String, CaseIterable, Hashable, Sendable {
    case comment
    case string
    case number
    /// `true`, `nil`, `None`, a Ruby symbol, and constants written in capitals, such as `MAX_SIZE`.
    case literal
    case keyword
    case type
    /// A function's name where it is declared or called.
    case function
    /// Swift's `@MainActor` and `#if`, a Python decorator, C's `#include`, Rust's `#[derive(Debug)]`.
    case attribute
    /// A markup tag's name, or an element in a style sheet's selector.
    case tag
    /// A JSON, YAML, TOML, or INI key, a markup attribute's name, or a style sheet property.
    case key
    /// A variable written with its sigil, such as a shell's `$HOME` or Ruby's `@name`.
    case variable
}

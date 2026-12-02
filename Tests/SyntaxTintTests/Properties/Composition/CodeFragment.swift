@testable import SyntaxTint

struct CodeFragment {
    let text: String
    let kind: SyntaxTokenKind
    let endsLine: Bool

    static func fragments(of grammar: CodeGrammar) -> [Self] {
        var fragments = [Self(text: "42", kind: .number, endsLine: false)]
        for marker in grammar.lineComments {
            fragments.append(Self(text: text(marker.text) + " note", kind: .comment, endsLine: true))
        }
        for delimiter in grammar.blockComments {
            fragments.append(Self(text: text(delimiter.open) + " note " + text(delimiter.close), kind: .comment, endsLine: false))
        }
        for delimiter in grammar.strings where !delimiter.opening.needsPrefix {
            let content = delimiter.isCharacterLiteral ? "x" : "text"
            fragments.append(Self(text: text(delimiter.open) + content + text(delimiter.close), kind: .string, endsLine: false))
        }
        return fragments
    }

    private static func text(_ units: [UInt16]) -> String {
        String(decoding: units, as: UTF16.self)
    }
}

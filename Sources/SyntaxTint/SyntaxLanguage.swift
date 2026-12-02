/// A language the highlighter knows. Find one with ``forFile(named:firstLine:)`` or ``forCodeBlock(info:)``, or use
/// a static member such as ``swift``, then call ``tokens(in:)``.
public struct SyntaxLanguage: Identifiable, Sendable {
    /// A short lowercase name, such as `swift` or `cpp`.
    public let id: String
    /// The name to show people, such as `Swift` or `C++`.
    public let name: String
    let fileExtensions: [String]
    let fileNames: [String]
    let fileNamePrefixes: [String]
    let codeBlockNames: [String]
    let interpreters: [String]
    let grammar: Grammar

    init(
        id: String, name: String, fileExtensions: [String] = [], fileNames: [String] = [], fileNamePrefixes: [String] = [],
        codeBlockNames: [String] = [], interpreters: [String] = [], grammar: Grammar
    ) {
        self.id = id
        self.name = name
        self.fileExtensions = fileExtensions
        self.fileNames = fileNames
        self.fileNamePrefixes = fileNamePrefixes
        self.codeBlockNames = codeBlockNames
        self.interpreters = interpreters
        self.grammar = grammar
    }

    /// The text's tokens in order, none overlapping. One pass over the text, in time proportional to its length.
    public func tokens(in text: String) -> [SyntaxToken] {
        grammar.tokens(in: SourceText(units: Array(text.utf16)))
    }
}

extension SyntaxLanguage: Hashable {
    public static func == (first: SyntaxLanguage, second: SyntaxLanguage) -> Bool {
        first.id == second.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

extension SyntaxLanguage: CustomStringConvertible {
    /// The language's ``name``, such as `C++`.
    public var description: String { name }
}

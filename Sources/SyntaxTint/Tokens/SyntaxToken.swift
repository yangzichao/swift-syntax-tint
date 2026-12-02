public import Foundation

/// A colored stretch of text. Text between tokens keeps the default color.
public struct SyntaxToken: Hashable, Sendable {
    public let kind: SyntaxTokenKind
    /// In UTF-16 code units, as `NSString`, `NSAttributedString`, and TextKit count them.
    public let range: NSRange

    public init(kind: SyntaxTokenKind, range: NSRange) {
        self.kind = kind
        self.range = range
    }
}

extension [SyntaxToken] {
    mutating func append(_ kind: SyntaxTokenKind, _ range: Range<Int>) {
        guard !range.isEmpty else { return }
        append(SyntaxToken(kind: kind, range: NSRange(location: range.lowerBound, length: range.count)))
    }
}

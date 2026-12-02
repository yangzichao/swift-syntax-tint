import Foundation
import SyntaxTint

struct ComposedCode {
    static let separators = [" ", "\n", "  ", "\n\n"]

    private(set) var text = ""
    private(set) var expectedTokens: [SyntaxToken] = []

    init(pieces: [String], fragmentsByText: [String: CodeFragment]) {
        var previous: CodeFragment?
        var isAfterSeparator = true
        for piece in pieces {
            guard let fragment = fragmentsByText[piece] else {
                append(previous?.endsLine == true && !piece.contains("\n") ? "\n" : piece)
                isAfterSeparator = true
                continue
            }
            if let previous, !isAfterSeparator { append(previous.endsLine ? "\n" : " ") }
            expectedTokens.append(SyntaxToken(kind: fragment.kind, range: NSRange(location: text.utf16.count, length: piece.utf16.count)))
            append(piece)
            previous = fragment
            isAfterSeparator = false
        }
    }

    private mutating func append(_ piece: String) {
        text += piece
    }
}

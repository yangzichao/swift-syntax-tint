import Foundation
import SyntaxTint

enum TokenShape {
    static func problem(in text: String, language: SyntaxLanguage) -> String? {
        let units = Array(text.utf16)
        var previousEnd = 0
        for token in language.tokens(in: text) {
            let start = token.range.location
            let end = NSMaxRange(token.range)
            if token.range.length <= 0 { return "\(token.kind) token at \(start) is empty" }
            if start < previousEnd { return "\(token.kind) token at \(start) starts before the previous one ends, at \(previousEnd)" }
            if end > units.count { return "\(token.kind) token ends at \(end), past the text's \(units.count) units" }
            if UTF16.isTrailSurrogate(units[start]) { return "\(token.kind) token at \(start) starts inside a character" }
            if UTF16.isLeadSurrogate(units[end - 1]) { return "\(token.kind) token ends inside a character, at \(end)" }
            previousEnd = end
        }
        return nil
    }
}

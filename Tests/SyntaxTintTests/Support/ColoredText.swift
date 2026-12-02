import Foundation
import SyntaxTint

func coloredText(_ text: String, as language: SyntaxLanguage) -> [String] {
    let units = Array(text.utf16)
    return language.tokens(in: text).map { token in
        let tokenUnits = units[token.range.location..<NSMaxRange(token.range)]
        return "\(token.kind.rawValue) \(String(decoding: tokenUnits, as: UTF16.self))"
    }
}

import Foundation
import SyntaxTint

func coloredText(_ text: String, as language: SyntaxLanguage) -> [String] {
    let nsText = text as NSString
    return language.tokens(in: text).map { "\($0.kind.rawValue) \(nsText.substring(with: $0.range))" }
}

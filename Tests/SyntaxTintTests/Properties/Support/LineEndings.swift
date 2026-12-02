import Foundation
import SyntaxTint

enum LineEndings {
    private static let lineFeed = UInt16(UInt8(ascii: "\n"))
    private static let carriageReturn = UInt16(UInt8(ascii: "\r"))

    static func problem(in text: String, language: SyntaxLanguage) -> String? {
        let windowsUnits = text.utf16.flatMap { $0 == lineFeed ? [carriageReturn, lineFeed] : [$0] }
        let windowsText = String(decoding: windowsUnits, as: UTF16.self)
        let offsets = windowsOffsets(of: text)
        let expected = language.tokens(in: text).map { token in
            let start = offsets[token.range.location]
            return SyntaxToken(kind: token.kind, range: NSRange(location: start, length: offsets[NSMaxRange(token.range)] - start))
        }
        let actual = language.tokens(in: windowsText)
        guard actual != expected else { return nil }
        guard let index = zip(actual, expected).enumerated().first(where: { $0.element.0 != $0.element.1 })?.offset else {
            return "with \\r\\n there are \(actual.count) tokens instead of \(expected.count)"
        }
        return "with \\r\\n, token \(index) is \(describe(actual[index], in: windowsUnits)) "
            + "instead of \(describe(expected[index], in: windowsUnits))"
    }

    private static func windowsOffsets(of text: String) -> [Int] {
        var offsets: [Int] = []
        var lineFeeds = 0
        for (offset, unit) in text.utf16.enumerated() {
            offsets.append(offset + lineFeeds)
            if unit == lineFeed { lineFeeds += 1 }
        }
        offsets.append(text.utf16.count + lineFeeds)
        return offsets
    }

    private static func describe(_ token: SyntaxToken, in units: [UInt16]) -> String {
        let end = min(NSMaxRange(token.range), units.count)
        let start = min(token.range.location, end)
        return "\(token.kind) \(String(decoding: units[start..<end], as: UTF16.self).debugDescription)"
    }
}

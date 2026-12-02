import Foundation
import SyntaxTint
import Testing

struct RepeatedSampleTests {
    @Test(arguments: LanguageSample.all)
    func aSampleTwiceColorsLikeTheSampleTwice(sample: LanguageSample) {
        let once = sample.language.tokens(in: sample.source)
        let secondStart = sample.source.utf16.count + 1
        let secondCopy = once.map { token in
            SyntaxToken(kind: token.kind, range: NSRange(location: token.range.location + secondStart, length: token.range.length))
        }
        #expect(sample.language.tokens(in: sample.source + "\n" + sample.source) == once + secondCopy)
    }
}

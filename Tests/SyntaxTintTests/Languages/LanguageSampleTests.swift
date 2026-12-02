import SyntaxTint
import Testing

struct LanguageSampleTests {
    @Test(arguments: LanguageSample.all)
    func sampleColorsAsExpected(sample: LanguageSample) {
        #expect(coloredText(sample.source, as: sample.language) == sample.expected)
    }

    @Test func everyLanguageHasASample() {
        #expect(Set(LanguageSample.all.map(\.language)) == Set(SyntaxLanguage.all))
    }
}

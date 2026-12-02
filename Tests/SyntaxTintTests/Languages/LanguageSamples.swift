import SyntaxTint
import Testing

struct LanguageSample: CustomTestStringConvertible, Sendable {
    let language: SyntaxLanguage
    let source: String
    let expected: [String]

    var testDescription: String { language.id }

    static let all: [Self] =
        appleSamples + buildToolsSamples + cFamilySamples + dataSamples + jvmSamples + scriptingSamples + systemsSamples + webSamples
}

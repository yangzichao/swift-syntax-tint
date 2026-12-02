import SyntaxTint
import Testing

struct CatalogTests {
    @Test func identifiersAreUnique() {
        let identifiers = SyntaxLanguage.all.map(\.id)
        #expect(Set(identifiers).count == identifiers.count)
    }

    @Test func everyLanguageIsFoundByItsIdentifierAsACodeBlock() {
        for language in SyntaxLanguage.all {
            #expect(SyntaxLanguage.forCodeBlock(info: language.id) == language, "\(language.id)")
        }
    }
}

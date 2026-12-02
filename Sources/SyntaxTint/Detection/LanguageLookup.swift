enum LanguageLookup {
    static let byFileName = firstClaims(SyntaxLanguage.all.map { language in language.fileNames.map { ($0, language) } })
    static let byFileExtension = firstClaims(SyntaxLanguage.all.map { language in language.fileExtensions.map { ($0, language) } })
    static let byInterpreter = firstClaims(SyntaxLanguage.all.map { language in language.interpreters.map { ($0, language) } })
    static let byFileNamePrefix = SyntaxLanguage.all.flatMap { language in language.fileNamePrefixes.map { ($0, language) } }
    static let byCodeBlockName = firstClaims(
        SyntaxLanguage.all.map { language in language.codeBlockNames.map { ($0, language) } }
            + SyntaxLanguage.all.map { language in [(language.id, language)] + language.fileExtensions.map { ($0, language) } })

    private static func firstClaims(_ claims: [[(String, SyntaxLanguage)]]) -> [String: SyntaxLanguage] {
        Dictionary(claims.joined().map { ($0.0, $0.1) }, uniquingKeysWith: { first, _ in first })
    }
}

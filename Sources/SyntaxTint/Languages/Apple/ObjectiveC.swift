extension SyntaxLanguage {
    /// Objective-C, from `.m` and `.mm` files.
    public static let objectiveC = SyntaxLanguage(
        id: "objectivec", name: "Objective-C", fileExtensions: ["m", "mm"],
        codeBlockNames: ["objectivec", "objective-c", "objc", "obj-c", "objective-cpp", "objcpp"], grammar: .code(.objectiveC))
}

extension CodeGrammar {
    static let objectiveC = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [StringDelimiter("@\"", close: "\""), .doubleQuoted, .characterLiteral],
        stringPrefixes: CodeGrammar.cStringPrefixes,
        words: WordTable(
            typeNamers: ["@interface", "@implementation", "@protocol", "@class", "struct", "enum", "union"],
            keywords: CodeGrammar.cKeywords + [
                "@autoreleasepool", "@catch", "@dynamic", "@encode", "@end", "@finally", "@import", "@optional", "@package",
                "@private", "@property", "@protected", "@public", "@required", "@selector", "@synchronized", "@synthesize",
                "@throw", "@try", "@available", "__block", "__strong", "__weak", "__unsafe_unretained", "assign", "atomic",
                "copy", "getter", "in", "nonatomic", "nonnull", "nullable", "null_resettable", "out", "readonly",
                "readwrite", "retain", "setter", "strong", "unsafe_unretained", "weak",
            ],
            literals: CodeGrammar.cLiterals + ["YES", "NO", "nil", "Nil", "self", "super"],
            types: CodeGrammar.cTypes + ["id", "instancetype", "BOOL", "SEL", "IMP", "Class", "NSInteger", "NSUInteger", "CGFloat"]),
        extraUnitsAnywhereInWord: [.atSign],
        capitalizedWords: .typesUnlessCalled,
        upperCaseWordsAreLiterals: true,
        lineLeadingNumberSignStartsDirective: true)
}

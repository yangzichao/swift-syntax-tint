struct CodeGrammar: Sendable {
    var lineComments: [LineCommentMarker] = []
    var blockComments: [BlockCommentDelimiter] = []
    var strings: [StringDelimiter] = []
    var stringPrefixes: Set<String> = []
    var stringPrefixesIgnoreCase = false
    var words = WordTable()
    var attributeMarkers: [AttributeMarker] = []
    var variableMarkers: [VariableMarker] = []
    var symbolMarker: UInt16?
    var extraUnitsAfterWordStart: Set<UInt16> = []
    var extraUnitsAnywhereInWord: Set<UInt16> = []

    var capitalizedWords = CapitalizedWordRule.plain
    var upperCaseWordsAreLiterals = false
    var wordsBeforeParenthesisAreFunctions = true
    var wordsBeforeExclamationMarkAreFunctions = false
    var wordsBeforeColonAreKeys = false
    var wordsBeforeEqualsAreKeys = false
    var quotedStringsBeforeColonAreKeys = false
    var numbersAreWholeScalars = false

    var lineLeadingKeys: LineLeadingKeys?
    var lineLeadingSectionsAreTypes = false
    var lineLeadingTargetsAreFunctions = false
    var lineLeadingNumberSignStartsDirective = false
    var keywordsOnlyAtLineStart = false
}

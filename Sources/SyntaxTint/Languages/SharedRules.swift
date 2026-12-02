extension LineCommentMarker {
    static let doubleSlash = LineCommentMarker("//")
    static let numberSign = LineCommentMarker("#")
    static let numberSignAfterSpace = LineCommentMarker("#", start: .afterSpace)
    static let shellNumberSign = LineCommentMarker("#", start: .afterSpaceOrShellOperator)
    static let doubleHyphen = LineCommentMarker("--")
}

extension BlockCommentDelimiter {
    static let slashStar = BlockCommentDelimiter("/*", "*/")
    static let nestingSlashStar = BlockCommentDelimiter("/*", "*/", nests: true)
}

extension StringDelimiter {
    static let doubleQuoted = StringDelimiter("\"")
    static let singleQuoted = StringDelimiter("'")
    static let characterLiteral = StringDelimiter("'", isCharacterLiteral: true)
    static let tripleDoubleQuoted = StringDelimiter("\"\"\"", spansLines: true)
    static let tripleSingleQuoted = StringDelimiter("'''", spansLines: true)
    static let backtickRaw = StringDelimiter("`", escape: nil, spansLines: true)
}

enum LineLeadingKeys: Sendable {
    case beforeColon
    case beforeEquals(allowsSpaces: Bool, leadingKeyword: String?)
}

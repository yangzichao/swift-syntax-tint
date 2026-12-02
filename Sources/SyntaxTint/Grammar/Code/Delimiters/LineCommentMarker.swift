struct LineCommentMarker: Sendable {
    enum Start: Sendable {
        case anywhere
        case afterSpace
        case afterSpaceOrShellOperator
    }

    let text: [UInt16]
    let start: Start

    init(_ text: String, start: Start = .anywhere) {
        self.text = text.utf16Units
        self.start = start
    }
}

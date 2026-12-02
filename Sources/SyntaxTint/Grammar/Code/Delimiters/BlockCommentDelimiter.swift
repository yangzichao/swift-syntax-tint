struct BlockCommentDelimiter: Sendable {
    let open: [UInt16]
    let close: [UInt16]
    /// Swift and Rust nest block comments; C closes at the first `*/`.
    let nests: Bool

    init(_ open: String, _ close: String, nests: Bool = false) {
        self.open = open.utf16Units
        self.close = close.utf16Units
        self.nests = nests
    }
}

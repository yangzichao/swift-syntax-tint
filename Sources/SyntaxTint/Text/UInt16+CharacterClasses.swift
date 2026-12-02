extension UInt16 {
    init(ascii scalar: Unicode.Scalar) {
        self = UInt16(scalar.value)
    }

    var isASCIILetter: Bool { isUppercaseASCIILetter || (Self.lowercaseA...Self.lowercaseZ).contains(self) }
    var isUppercaseASCIILetter: Bool { (Self.uppercaseA...Self.uppercaseZ).contains(self) }
    var isASCIIDigit: Bool { (Self.digitZero...Self.digitNine).contains(self) }
    var isLineBreak: Bool { self == .lineFeed || self == .carriageReturn }
    var isSpaceOrTab: Bool { self == .space || self == .tab }
    var isWhitespace: Bool { isSpaceOrTab || isLineBreak || self == .formFeed }
    var isHighSurrogate: Bool { UTF16.isLeadSurrogate(self) }
    var asciiLowercased: UInt16 { isUppercaseASCIILetter ? self - Self.uppercaseA + Self.lowercaseA : self }

    /// Both halves of a surrogate pair are above ASCII, so a word never ends inside a character.
    var startsWord: Bool { isASCIILetter || self == .underscore || self > Self.lastASCII }
    var continuesWord: Bool { startsWord || isASCIIDigit }

    static let outsideText: UInt16 = 0
    static let tab = UInt16(ascii: "\t")
    static let formFeed = UInt16(ascii: "\u{0C}")
    static let lastASCII = UInt16(ascii: "\u{7F}")
    static let uppercaseA = UInt16(ascii: "A")
    static let uppercaseZ = UInt16(ascii: "Z")
    static let lowercaseA = UInt16(ascii: "a")
    static let lowercaseZ = UInt16(ascii: "z")
    static let digitZero = UInt16(ascii: "0")
    static let digitNine = UInt16(ascii: "9")
    static let lineFeed = UInt16(ascii: "\n")
    static let carriageReturn = UInt16(ascii: "\r")
    static let space = UInt16(ascii: " ")
    static let exclamationMark = UInt16(ascii: "!")
    static let quotationMark = UInt16(ascii: "\"")
    static let numberSign = UInt16(ascii: "#")
    static let dollarSign = UInt16(ascii: "$")
    static let ampersand = UInt16(ascii: "&")
    static let apostrophe = UInt16(ascii: "'")
    static let leftParenthesis = UInt16(ascii: "(")
    static let rightParenthesis = UInt16(ascii: ")")
    static let plusSign = UInt16(ascii: "+")
    static let comma = UInt16(ascii: ",")
    static let hyphen = UInt16(ascii: "-")
    static let period = UInt16(ascii: ".")
    static let slash = UInt16(ascii: "/")
    static let colon = UInt16(ascii: ":")
    static let semicolon = UInt16(ascii: ";")
    static let lessThanSign = UInt16(ascii: "<")
    static let equalsSign = UInt16(ascii: "=")
    static let greaterThanSign = UInt16(ascii: ">")
    static let questionMark = UInt16(ascii: "?")
    static let atSign = UInt16(ascii: "@")
    static let leftSquareBracket = UInt16(ascii: "[")
    static let backslash = UInt16(ascii: "\\")
    static let rightSquareBracket = UInt16(ascii: "]")
    static let underscore = UInt16(ascii: "_")
    static let leftCurlyBracket = UInt16(ascii: "{")
    static let verticalLine = UInt16(ascii: "|")
    static let rightCurlyBracket = UInt16(ascii: "}")
    static let percentSign = UInt16(ascii: "%")
}

extension String {
    var utf16Units: [UInt16] { Array(utf16) }
}

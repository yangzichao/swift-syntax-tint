extension UInt16 {
    init(ascii scalar: Unicode.Scalar) {
        self = UInt16(scalar.value)
    }

    var isASCIILetter: Bool { (0x41...0x5A).contains(self) || (0x61...0x7A).contains(self) }
    var isUppercaseASCIILetter: Bool { (0x41...0x5A).contains(self) }
    var isASCIIDigit: Bool { (0x30...0x39).contains(self) }
    var isLineBreak: Bool { self == 0x0A || self == 0x0D }
    var isSpaceOrTab: Bool { self == 0x20 || self == 0x09 }
    var isWhitespace: Bool { isSpaceOrTab || isLineBreak || self == 0x0C }
    var isHighSurrogate: Bool { (0xD800...0xDBFF).contains(self) }
    var asciiLowercased: UInt16 { isUppercaseASCIILetter ? self + 0x20 : self }

    /// Both halves of a surrogate pair are above ASCII, so a word never ends inside a character.
    var startsWord: Bool { isASCIILetter || self == .underscore || self >= 0x80 }
    var continuesWord: Bool { startsWord || isASCIIDigit }

    static let outsideText: UInt16 = 0
    static let tab = UInt16(ascii: "\t")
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

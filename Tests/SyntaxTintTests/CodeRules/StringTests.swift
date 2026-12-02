import SyntaxTint
import Testing

struct StringTests {
    @Test func escapedQuoteStaysInsideTheString() {
        #expect(coloredText(#"x = "a \"b\" c" + d"#, as: .javaScript) == [#"string "a \"b\" c""#])
    }

    @Test func unclosedStringEndsAtTheLineBreak() {
        #expect(coloredText("let s = \"abc\nlet t = 1", as: .swift) == ["keyword let", "string \"abc", "keyword let", "number 1"])
    }

    @Test(arguments: ["\n", "\r\n"])
    func backslashAtTheLineEndContinuesTheString(lineBreak: String) {
        let source = "s = \"a\\\(lineBreak)b\"; t = 1"
        #expect(coloredText(source, as: .javaScript) == ["string \"a\\\(lineBreak)b\"", "number 1"])
    }

    @Test func tripleQuotedStringSpansLines() {
        #expect(coloredText("x = \"\"\"a\nb\"\"\"", as: .python) == ["string \"\"\"a\nb\"\"\""])
    }

    @Test func stringPrefixIsPartOfTheString() {
        #expect(coloredText(#"f"hi" rb'x' F"y" print"z""#, as: .python) == [#"string f"hi""#, "string rb'x'", #"string F"y""#])
        #expect(coloredText(#"raw"a\b""#, as: .scala) == [#"string raw"a\b""#])
    }

    @Test func prefixedStringRightBeforeACommentLeavesIt() {
        #expect(coloredText(##"x = f"a"# c"##, as: .python) == [#"string f"a""#, "comment # c"])
    }

    @Test func quoteRightAfterAWordOpensNoString() {
        #expect(coloredText("key: it's fine", as: .yaml) == ["key key"])
    }

    @Test func characterLiteralIsOneCharacterOrOneEscape() {
        #expect(
            coloredText(#"fn f<'a>(x: &'a str) -> char { 'b'; '\n'; '\u{1F600}'; '😀' }"#, as: .rust) == [
                "keyword fn", "function f", "type str", "type char", "string 'b'", #"string '\n'"#, #"string '\u{1F600}'"#, "string '😀'",
            ])
    }

    @Test func theLongestCharacterEscapeIsStillOneLiteral() {
        #expect(coloredText(#"'\u{10FFFF}'"#, as: .rust) == [#"string '\u{10FFFF}'"#])
    }

    @Test func rawStringsIgnoreBackslashes() {
        #expect(coloredText(#"R"(a "q" \ b)" x"#, as: .cPlusPlus) == [#"string R"(a "q" \ b)""#])
        #expect(coloredText(##"r#"a "b" \ c"# x"##, as: .rust) == [##"string r#"a "b" \ c"#"##])
        #expect(coloredText(##"#"a \ "b""# x"##, as: .swift) == [##"string #"a \ "b""#"##])
        #expect(coloredText("#\"\"\"\na \\ \"\n\"\"\"#", as: .swift) == ["string #\"\"\"\na \\ \"\n\"\"\"#"])
        #expect(coloredText(#"echo 'a\' b"#, as: .shell) == [#"string 'a\'"#])
    }

    @Test func quotedStringBeforeAColonIsAKey() {
        #expect(coloredText(#"{"name": "x", "n" : 1}"#, as: .json) == [#"key "name""#, #"string "x""#, #"key "n""#, "number 1"])
    }

    @Test func rawDelimiterWithoutItsPrefixStaysAPlainString() {
        #expect(coloredText(#"x = "a\"b""#, as: .rust) == [#"string "a\"b""#])
    }

    @Test func prefixThatNeedsADelimiterDoesNotOpenAPlainString() {
        #expect(coloredText(#"b"\"" r"\" x"#, as: .rust) == [#"string b"\"""#, #"string r"\""#])
    }

    @Test func rawStringRunsOnAcrossLines() {
        #expect(coloredText("R\"(a\nb)\" x", as: .cPlusPlus) == ["string R\"(a\nb)\""])
    }
}

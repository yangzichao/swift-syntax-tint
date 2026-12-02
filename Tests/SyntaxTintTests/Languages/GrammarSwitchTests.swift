import SyntaxTint
import Testing

struct GrammarSwitchTests {
    @Test(arguments: [
        SyntaxLanguage.c, .cPlusPlus, .objectiveC, .cSharp, .java, .kotlin, .scala, .groovy, .dart, .javaScript, .typeScript, .rust,
        .python, .ruby, .php,
    ])
    func upperCaseWordIsALiteral(language: SyntaxLanguage) {
        #expect(coloredText("f(MAX_SIZE)", as: language) == ["function f", "literal MAX_SIZE"])
    }

    @Test(arguments: [SyntaxLanguage.python, .dart, .javaScript, .typeScript, .java, .groovy, .kotlin, .scala])
    func annotationTakesADottedName(language: SyntaxLanguage) {
        #expect(coloredText("@a.b", as: language) == ["attribute @a.b"])
    }

    @Test(arguments: [SyntaxLanguage.python, .groovy])
    func tripleSingleQuotedStringSpansLines(language: SyntaxLanguage) {
        #expect(coloredText("'''a\nb'''", as: language) == ["string '''a\nb'''"])
    }

    @Test(arguments: ["r##\"a\nb\"##", "r#\"a\nb\"#", "r\"a\nb\"", "\"a\nb\""])
    func rustStringsSpanLines(literal: String) {
        #expect(coloredText(literal, as: .rust) == ["string " + literal])
    }

    @Test(arguments: [SyntaxLanguage.javaScript, .typeScript])
    func templateStringSpansLines(language: SyntaxLanguage) {
        #expect(coloredText("`a\nb`", as: language) == ["string `a\nb`"])
    }

    @Test(arguments: [SyntaxLanguage.go, .sql])
    func backtickRawStringSpansLines(language: SyntaxLanguage) {
        #expect(coloredText("`a\\\nb`", as: language) == ["string `a\\\nb`"])
    }

    @Test(arguments: [SyntaxLanguage.kotlin, .scala])
    func rawTripleQuotedStringSpansLines(language: SyntaxLanguage) {
        let literal = "\"\"\"a\\\nb\"\"\""
        #expect(coloredText(literal, as: language) == ["string " + literal])
    }

    @Test(arguments: [SyntaxLanguage.c, .cPlusPlus, .objectiveC, .cSharp])
    func numberSignAtTheLineStartIsADirective(language: SyntaxLanguage) {
        #expect(coloredText("#if DEBUG", as: language) == ["attribute #if", "literal DEBUG"])
    }

    @Test func tomlLiteralStringSpansLinesCallsAreTextAndNumbersAreWholeValues() {
        #expect(
            coloredText("a = '''\nx\n'''\nb = f(x)\nv = 1.2.3", as: .toml) == [
                "key a", "string '''\nx\n'''", "key b", "key v",
            ])
    }

    @Test func yamlQuotedValuesSpanLinesLiteralsIgnoreCaseCallsAreTextAndNumbersAreWholeValues() {
        #expect(
            coloredText("a: \"x\n  y\"\nb: 'z\n  w'\nc: TRUE\nd: f(x)\ne: 1.2.3", as: .yaml) == [
                "key a", "string \"x\n  y\"", "key b", "string 'z\n  w'", "key c", "literal TRUE", "key d", "key e",
            ])
    }

    @Test func phpKeywordsIgnoreCase() {
        #expect(coloredText("Function f() { ECHO 1; }", as: .php) == ["keyword Function", "function f", "keyword ECHO", "number 1"])
    }

    @Test func shellQuotedStringsSpanLines() {
        #expect(
            coloredText("echo \"a\nb\" 'c\nd' `e\nf`", as: .shell) == ["string \"a\nb\"", "string 'c\nd'", "string `e\nf`"])
    }

    @Test func rubyCommandStringSpansLines() {
        #expect(coloredText("x = `ls\npwd`", as: .ruby) == ["string `ls\npwd`"])
    }

    @Test func luaLongStringSpansLines() {
        #expect(coloredText("s = [[a\\\nb]]", as: .lua) == ["string [[a\\\nb]]"])
    }

    @Test func sqlStringSpansLines() {
        #expect(coloredText("SELECT 'a\nb'", as: .sql) == ["keyword SELECT", "string 'a\nb'"])
    }

    @Test func jsonHasNoFunctionCalls() {
        #expect(coloredText(#"callback({"a": 1})"#, as: .json) == [#"key "a""#, "number 1"])
    }

    @Test func dotEnvQuotedValuesSpanLinesAndCallsAreNotFunctions() {
        #expect(
            coloredText("A=\"a\nb\"\nB='c\nd'\nC=f(x)", as: .dotEnv) == [
                "key A", "string \"a\nb\"", "key B", "string 'c\nd'", "key C",
            ])
    }

    @Test func dotEnvNumberIsTheWholeValue() {
        #expect(coloredText("V=1.2.3\nP=80", as: .dotEnv) == ["key V", "key P", "number 80"])
    }

    @Test(arguments: [SyntaxLanguage.dotEnv, .shell])
    func assignedNameHasNoSpaceBeforeTheEqualsSign(language: SyntaxLanguage) {
        #expect(coloredText("A = b", as: language).isEmpty)
    }

    @Test func iniLiteralsIgnoreCaseCallsAreTextAndNumbersAreWholeValues() {
        #expect(
            coloredText("a = TRUE\nb = f(x)\nv = 1.2.3\np = 80", as: .ini) == [
                "key a", "literal TRUE", "key b", "key v", "key p", "number 80",
            ])
    }

    @Test(arguments: [#"""""#, #"@""#, #"$@""#, #"@$""#])
    func cSharpVerbatimAndRawStringsSpanLines(opening: String) {
        let closing = opening.hasPrefix(#"""""#) ? #"""""# : #"""#
        let literal = opening + "a\nb" + closing
        #expect(coloredText(literal, as: .cSharp) == ["string " + literal])
    }
}

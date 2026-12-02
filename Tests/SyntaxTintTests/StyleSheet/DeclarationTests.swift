import SyntaxTint
import Testing

struct DeclarationTests {
    @Test func propertiesNumbersColorsAndUnits() {
        #expect(
            coloredText("p { color: #fff; margin: -2px .5em 50%; }", as: .css) == [
                "tag p", "key color", "number #fff", "key margin", "number -2px", "number .5em", "number 50%",
            ])
    }

    @Test func valueWordsFunctionsAndFlags() {
        let css =
            #"b { background: url(img/a.png) no-repeat; font: 12px "Helvetica", sans-serif !important; width: calc(100% - var(--gap)); }"#
        #expect(
            coloredText(css, as: .css) == [
                "tag b", "key background", "function url", "string img/a.png", "literal no-repeat", "key font", "number 12px",
                #"string "Helvetica""#, "literal sans-serif", "keyword !important", "key width", "function calc", "number 100%",
                "function var", "variable --gap",
            ])
    }

    @Test(arguments: ["\n", "\r\n"])
    func backslashAtTheLineEndContinuesTheString(lineBreak: String) {
        let source = "a::after { content: \"x\\\(lineBreak)y\"; }"
        #expect(coloredText(source, as: .css).contains("string \"x\\\(lineBreak)y\""))
    }

    @Test func quotedValueWithABraceStaysAProperty() {
        #expect(coloredText(#"a { content: "{"; }"#, as: .css) == ["tag a", "key content", #"string "{""#])
    }

    @Test func atRulesAndTheirPreludes() {
        #expect(
            coloredText("@media (max-width: 600px) { .a { display: none } }\n@import url(\"x.css\");", as: .css) == [
                "keyword @media", "key max-width", "number 600px", "type .a", "key display", "literal none", "keyword @import",
                "function url", #"string "x.css""#,
            ])
    }

    @Test func scssVariablesInterpolationAndMixins() {
        #expect(
            coloredText("$gap: 4px; // c\n.a { margin: $gap; width: #{$w}px; @include pad(2); @include reset; }", as: .scss) == [
                "variable $gap", "number 4px", "comment // c", "type .a", "key margin", "variable $gap", "key width", "variable #{$w}",
                "literal px", "keyword @include", "function pad", "number 2", "keyword @include", "function reset",
            ])
    }

    @Test func lessVariablesAreToldFromAtRules() {
        #expect(
            coloredText("@c: red;\n.a { color: @c; }\n@media screen {}", as: .less) == [
                "variable @c", "literal red", "type .a", "key color", "variable @c", "keyword @media", "literal screen",
            ])
    }
}

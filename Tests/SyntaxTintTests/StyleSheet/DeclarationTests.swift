import SyntaxTint
import Testing

struct DeclarationTests {
    @Test func propertiesNumbersColorsAndUnits() {
        #expect(
            coloredText("p { color: #fff; margin: -2px .5em 50%; }", as: .css) == [
                "tag p", "key color", "number #fff", "key margin", "number -2px", "number .5em", "number 50%",
            ])
    }

    @Test func unquotedURLLeavesOutTheSpacesAroundItsPath() {
        #expect(
            coloredText("b { background: url( img/a.png ) }", as: .css) == [
                "tag b", "key background", "function url", "string img/a.png",
            ])
        #expect(coloredText("b { background: url( ) }", as: .css) == ["tag b", "key background", "function url"])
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
        #expect(coloredText(#".a { content:"x";b{} }"#, as: .css) == ["type .a", "key content", #"string "x""#, "tag b"])
    }

    @Test func closingBraceEndsAValueWithoutASemicolon() {
        #expect(coloredText(".a { color: red }\nb {}", as: .css) == ["type .a", "key color", "literal red", "tag b"])
    }

    @Test func atRuleBlockLeavesThePrelude() {
        #expect(
            coloredText("@media screen { a { color: red } }", as: .css) == [
                "keyword @media", "literal screen", "tag a", "key color", "literal red",
            ])
    }

    @Test func declarationsWithoutABlockAroundThem() {
        #expect(
            coloredText("display: flex;\nmargin: 0 auto;", as: .css) == [
                "key display", "literal flex", "key margin", "number 0", "literal auto",
            ])
        #expect(coloredText("display:flex;", as: .css) == ["key display", "literal flex"])
        #expect(coloredText("color: red", as: .css) == ["key color", "literal red"])
        #expect(coloredText("width:#{$w};", as: .scss) == ["key width", "variable #{$w}"])
    }

    @Test func insideABlockTheColonAloneMarksADeclaration() {
        #expect(coloredText(".a{color:red}", as: .css) == ["type .a", "key color", "literal red"])
    }

    @Test func wordBeforeAColonWithoutABlockIsASelectorWhenNothingMarksADeclaration() {
        #expect(coloredText("a:hover, b:focus", as: .css) == ["tag a", "keyword :hover", "tag b", "keyword :focus"])
        #expect(coloredText("a:hover {}", as: .css) == ["tag a", "keyword :hover"])
        #expect(coloredText("a: b {}", as: .css) == ["tag a", "tag b"])
    }

    @Test func declarationAtTheEndOfAnUnclosedBlock() {
        #expect(coloredText(".a { color: red", as: .css) == ["type .a", "key color", "literal red"])
    }

    @Test func semicolonRightAfterAStringOrInterpolationEndsTheDeclaration() {
        #expect(
            coloredText(#"a { content: "x";color: red }"#, as: .css) == [
                "tag a", "key content", #"string "x""#, "key color", "literal red",
            ])
        #expect(
            coloredText("a { width: #{$w};color: red }", as: .scss) == ["tag a", "key width", "variable #{$w}", "key color", "literal red"])
    }

    @Test func atRulesAndTheirPreludes() {
        #expect(
            coloredText("@media (max-width: 600px) { .a { display: none } }\n@import url(\"x.css\");", as: .css) == [
                "keyword @media", "key max-width", "number 600px", "type .a", "key display", "literal none", "keyword @import",
                "function url", #"string "x.css""#,
            ])
    }

    @Test func unclosedInterpolationStopsAtTheLineEnd() {
        #expect(coloredText("#{$a\n.b {}", as: .scss) == ["variable #{$a", "type .b"])
    }

    @Test func scssVariableDeclarationTakesAValue() {
        #expect(coloredText("$c: red;", as: .scss) == ["variable $c", "literal red"])
    }

    @Test func scssMixinAndFunctionNameTheNextWord() {
        #expect(
            coloredText("@mixin pad {}\n@function half ($n) {}", as: .scss) == [
                "keyword @mixin", "function pad", "keyword @function", "function half", "variable $n",
            ])
        #expect(coloredText("@include pad(a);", as: .scss) == ["keyword @include", "function pad", "literal a"])
        #expect(
            coloredText("@include media using ($bp) {}", as: .scss) == [
                "keyword @include", "function media", "literal using", "variable $bp",
            ])
    }

    @Test func punctuationRightAfterAMarkerStillCounts() {
        #expect(coloredText("@font-face{font-display: swap}", as: .css) == ["keyword @font-face", "key font-display", "literal swap"])
        #expect(coloredText("@font-face{color: #fff}", as: .css) == ["keyword @font-face", "key color", "number #fff"])
        #expect(coloredText(".a{color: red}", as: .css) == ["type .a", "key color", "literal red"])
        #expect(coloredText("a:hover{color: red}", as: .css) == ["tag a", "keyword :hover", "key color", "literal red"])
        #expect(
            coloredText("a { color: red !important;b: 1 }", as: .css) == [
                "tag a", "key color", "literal red", "keyword !important", "key b", "number 1",
            ])
    }

    @Test func scssVariablesInterpolationAndMixins() {
        #expect(
            coloredText("$gap: 4px; // c\n.a { margin: $gap; width: #{$w}px; @include pad(2); @include reset; }", as: .scss) == [
                "variable $gap", "number 4px", "comment // c", "type .a", "key margin", "variable $gap", "key width", "variable #{$w}",
                "literal px", "keyword @include", "function pad", "number 2", "keyword @include", "function reset",
            ])
    }

    @Test func oneSlashIsNotALineComment() {
        #expect(coloredText(".a { width: 10px / 2; }", as: .scss) == ["type .a", "key width", "number 10px", "number 2"])
    }

    @Test func plainCSSHasNoPreprocessorVariables() {
        #expect(!coloredText("$gap: 1px;\n@gap: 1px;\n.a { margin: $gap @gap; }", as: .css).contains { $0.hasPrefix("variable ") })
    }

    @Test func blockCommentCloseIsSearchedAfterItsOpening() {
        #expect(coloredText("/*/ .b */ .a {}", as: .css) == ["comment /*/ .b */", "type .a"])
        #expect(coloredText(".a /* c */{ color: red }", as: .css) == ["type .a", "comment /* c */", "key color", "literal red"])
    }

    @Test func lessVariablesAreToldFromAtRules() {
        #expect(
            coloredText("@c: red;\n.a { color: @c; }\n@media screen {}", as: .less) == [
                "variable @c", "literal red", "type .a", "key color", "variable @c", "keyword @media", "literal screen",
            ])
    }

    @Test func semicolonRightAfterACommentEndsTheDeclaration() {
        #expect(
            coloredText(".a { color: red/* c */;margin: 0 }", as: .css) == [
                "type .a", "key color", "literal red", "comment /* c */", "key margin", "number 0",
            ])
    }
}

import SyntaxTint
import Testing

struct MarkupTests {
    @Test func tagNamesAttributesAndValues() {
        #expect(
            coloredText(#"<a href="x" data-id=7 hidden>t</a>"#, as: .html) == [
                "tag a", "key href", #"string "x""#, "key data-id", "string 7", "key hidden", "tag a",
            ])
    }

    @Test func declarationCommentAndEntities() {
        #expect(
            coloredText("<!DOCTYPE html><!-- c --><p>&amp; &#169; && x</p>", as: .html) == [
                "keyword DOCTYPE", "comment <!-- c -->", "tag p", "literal &amp;", "literal &#169;", "tag p",
            ])
    }

    @Test func declarationTakesItsQuotedValues() {
        #expect(coloredText(#"<!ENTITY a "<b>"><p>"#, as: .html) == ["keyword ENTITY", #"string "<b>""#, "tag p"])
    }

    @Test func textRightAfterACommentOrDeclarationIsNotATag() {
        #expect(coloredText("<!-- c -->text", as: .html) == ["comment <!-- c -->"])
        #expect(coloredText("<!DOCTYPE html>text", as: .html) == ["keyword DOCTYPE"])
    }

    @Test func entityNeedsANameAndLeavesTheNextTag() {
        #expect(coloredText("&; &#; &amp;<b>", as: .html) == ["literal &amp;", "tag b"])
    }

    @Test func entityNameHasALengthLimit() {
        let longest = "&" + String(repeating: "a", count: 31) + ";"
        let tooLong = "&" + String(repeating: "a", count: 32) + ";"
        #expect(coloredText(longest + " " + tooLong, as: .html) == ["literal " + longest])
    }

    @Test func lessThanSignInTextIsNotATag() {
        #expect(coloredText("a < b && c <= d", as: .html).isEmpty)
    }

    @Test func scriptContentIsJavaScript() {
        #expect(
            coloredText("<script>const a = 1 // </script><p>", as: .html) == [
                "tag script", "keyword const", "number 1", "comment // ", "tag script", "tag p",
            ])
    }

    @Test func scriptLanguageAttributePicksTheGrammar() {
        #expect(
            coloredText(#"<script lang="ts">let x: number</script>"#, as: .html) == [
                "tag script", "key lang", #"string "ts""#, "keyword let", "type number", "tag script",
            ])
    }

    @Test func styleContentIsCSS() {
        #expect(
            coloredText("<style>a { color: red }</STYLE>", as: .html) == ["tag style", "tag a", "key color", "literal red", "tag STYLE"])
    }

    @Test func styleContentStartsRightAfterTheTag() {
        #expect(
            coloredText(#"<style lang="scss">// c"#, as: .html) == ["tag style", "key lang", #"string "scss""#, "comment // c"])
    }

    @Test func xmlInstructionsCharacterDataAndNoEmbedding() {
        #expect(
            coloredText(#"<?xml version="1.0"?><plist><![CDATA[x]]></plist><script>let</script>"#, as: .xml) == [
                #"attribute <?xml version="1.0"?>"#, "tag plist", "string <![CDATA[x]]>", "tag plist", "tag script", "tag script",
            ])
    }

    @Test func tagNamesTakeHyphensColonsAndPeriods() {
        #expect(
            coloredText("<my-tag></my-tag><svg:rect/><Menu.Item/>", as: .html) == [
                "tag my-tag", "tag my-tag", "tag svg:rect", "tag Menu.Item",
            ])
    }

    @Test func selfClosingTags() {
        #expect(coloredText("<br/><img src=a.png /><i/>", as: .html) == ["tag br", "tag img", "key src", "string a.png", "tag i"])
    }

    @Test func unclosedTagEndsAtTheNextTag() {
        #expect(coloredText("<a href=\"x\"\n<b>", as: .html) == ["tag a", "key href", #"string "x""#, "tag b"])
    }

    @Test func spacesAroundTheEqualsSign() {
        #expect(coloredText("<a b = \"x\" c =\ny>", as: .html) == ["tag a", "key b", "string \"x\"", "key c", "string y"])
    }

    @Test func openingQuoteAtTheEndIsAnEmptyValue() {
        #expect(coloredText("<a b=\"", as: .html) == ["tag a", "key b", "string \""])
    }

    @Test func vueDirectivesAreAttributeNames() {
        #expect(
            coloredText(#"<c :value="v" @click="go" #default />"#, as: .html) == [
                "tag c", "key :value", #"string "v""#, "key @click", #"string "go""#, "key #default",
            ])
    }

    @Test func endTagAtTheVeryEndClosesTheScript() {
        #expect(coloredText("<script>let a</SCRIPT", as: .html) == ["tag script", "keyword let", "tag SCRIPT"])
    }
}

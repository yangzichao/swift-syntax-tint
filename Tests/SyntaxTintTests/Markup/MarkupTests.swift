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

    @Test func xmlInstructionsCharacterDataAndNoEmbedding() {
        #expect(
            coloredText(#"<?xml version="1.0"?><plist><![CDATA[x]]></plist><script>let</script>"#, as: .xml) == [
                #"attribute <?xml version="1.0"?>"#, "tag plist", "string <![CDATA[x]]>", "tag plist", "tag script", "tag script",
            ])
    }

    @Test func selfClosingTags() {
        #expect(coloredText("<br/><img src=a.png />", as: .html) == ["tag br", "tag img", "key src", "string a.png"])
    }

    @Test func unclosedTagEndsAtTheNextTag() {
        #expect(coloredText("<a href=\"x\"\n<b>", as: .html) == ["tag a", "key href", #"string "x""#, "tag b"])
    }

    @Test func vueDirectivesAreAttributeNames() {
        #expect(
            coloredText(#"<c :value="v" @click="go" #default />"#, as: .html) == [
                "tag c", "key :value", #"string "v""#, "key @click", #"string "go""#, "key #default",
            ])
    }
}

import SyntaxTint
import Testing

struct SelectorTests {
    @Test func tagsClassesIdsAndPseudoSelectors() {
        #expect(
            coloredText("a.card > #main:hover::before, *[type=\"text\"] {}", as: .css) == [
                "tag a", "type .card", "type #main", "keyword :hover", "keyword ::before", "key type", #"string "text""#,
            ])
    }

    @Test func attributeSelectorEndsAtItsBracket() {
        #expect(coloredText("input[type] b {}", as: .css) == ["tag input", "key type", "tag b"])
    }

    @Test func doubleColonIsAPseudoElementEvenWithoutABlockAfterIt() {
        #expect(coloredText(".a { b::after", as: .css) == ["type .a", "tag b", "keyword ::after"])
    }

    @Test func topLevelWordBeforeAColonIsASelector() {
        #expect(coloredText("a:hover", as: .css) == ["tag a", "keyword :hover"])
        #expect(coloredText(".a {}\nb:hover", as: .css) == ["type .a", "tag b", "keyword :hover"])
        #expect(coloredText("}\nb:hover", as: .css) == ["tag b", "keyword :hover"])
    }

    @Test func idMayStartWithAHyphenButNeedsAName() {
        #expect(coloredText("#-a # b {}", as: .css) == ["type #-a", "tag b"])
    }

    @Test func nestedSelectorIsNotAProperty() {
        #expect(
            coloredText(".a { &:hover { color: red; } b:focus { x: 1 } }", as: .scss) == [
                "type .a", "keyword :hover", "key color", "literal red", "tag b", "keyword :focus", "key x", "number 1",
            ])
    }

    @Test func doubleSlashIsNotACommentInCSS() {
        #expect(coloredText("a // b", as: .css) == ["tag a", "tag b"])
        #expect(coloredText("a // b", as: .scss) == ["tag a", "comment // b"])
        #expect(coloredText("a // b", as: .less) == ["tag a", "comment // b"])
    }

    @Test func scssLineCommentStartsTheTextOrFollowsASpace() {
        #expect(coloredText("// a\nb//c", as: .scss) == ["comment // a", "tag b", "tag c"])
    }
}

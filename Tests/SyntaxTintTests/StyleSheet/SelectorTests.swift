import SyntaxTint
import Testing

struct SelectorTests {
    @Test func tagsClassesIdsAndPseudoSelectors() {
        #expect(
            coloredText("a.card > #main:hover::before, *[type=\"text\"] {}", as: .css) == [
                "tag a", "type .card", "type #main", "keyword :hover", "keyword ::before", "key type", #"string "text""#,
            ])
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
    }
}

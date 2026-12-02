import SyntaxTint
import Testing

struct CommentTests {
    @Test func lineCommentRunsToTheEndOfTheLine() {
        #expect(coloredText("let a = 1 // note\nlet b", as: .swift) == ["keyword let", "number 1", "comment // note", "keyword let"])
    }

    @Test func swiftBlockCommentsNest() {
        #expect(coloredText("/* a /* b */ c */ x", as: .swift) == ["comment /* a /* b */ c */"])
    }

    @Test func cBlockCommentsCloseAtTheFirstClose() {
        #expect(coloredText("/* a /* b */ c */", as: .c) == ["comment /* a /* b */"])
    }

    @Test func blockCommentRightAfterAnotherIsItsOwnComment() {
        #expect(coloredText("/* a *//* b */", as: .c) == ["comment /* a */", "comment /* b */"])
    }

    @Test func unclosedBlockCommentRunsToTheEnd() {
        #expect(coloredText("a /* b\nc", as: .c) == ["comment /* b\nc"])
    }

    @Test func shellNumberSignNeedsASeparatorBeforeIt() {
        #expect(coloredText("echo a#b $# # note", as: .shell) == ["variable $#", "comment # note"])
    }

    @Test func shellNumberSignStartsACommentAfterAnOperator() {
        #expect(coloredText("echo a;#b", as: .shell) == ["comment #b"])
    }

    @Test func dataFormatsNeedASpaceBeforeAComment() {
        #expect(coloredText("key: a;#b # note", as: .yaml) == ["key key", "comment # note"])
        #expect(coloredText("name = a;b ; note", as: .ini) == ["key name", "comment ; note"])
        #expect(coloredText("TOKEN=a#b # note", as: .dotEnv) == ["key TOKEN", "comment # note"])
    }

    @Test func shebangLineIsAComment() {
        #expect(
            coloredText("#!/usr/bin/env python3\nprint(1)", as: .python) == [
                "comment #!/usr/bin/env python3", "function print", "number 1",
            ])
        #expect(
            coloredText("#!/usr/bin/swift\nimport Foundation", as: .swift) == [
                "comment #!/usr/bin/swift", "keyword import", "type Foundation",
            ])
    }
}

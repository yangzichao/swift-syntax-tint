import SyntaxTint
import Testing

struct YAMLTests {
    @Test func keysListItemsAndQuotedKeys() {
        #expect(
            coloredText("name: tint\nlist:\n  - a: 1\n  - b\nurl: http://x#y # c\n\"q\": yes", as: .yaml) == [
                "key name", "key list", "key a", "number 1", "key url", "comment # c", #"key "q""#, "literal yes",
            ])
    }

    @Test func blockScalarLinesAreText() {
        #expect(
            coloredText("run: |\n  echo a: b\n\n  ls\nnext: 1", as: .yaml) == [
                "key run", "string   echo a: b\n\n  ls", "key next", "number 1",
            ])
    }

    @Test func blockScalarEndsAtALineIndentedNoFurtherThanItsKey() {
        #expect(
            coloredText("steps:\n  - run: |\n      echo x: y\n  - name: z", as: .yaml) == [
                "key steps", "key run", "string       echo x: y", "key name",
            ])
    }

    @Test func blockScalarIndicatorTakesModifiers() {
        #expect(coloredText("a: >-\n  text\nb: 1", as: .yaml) == ["key a", "string   text", "key b", "number 1"])
        #expect(coloredText("a: |x\n  b: 1", as: .yaml) == ["key a", "key b", "number 1"])
    }

    @Test func anchorsAliasesAndTags() {
        #expect(
            coloredText("base: &base\n  a: 1\nchild: *base\nn: !!int 3", as: .yaml) == [
                "key base", "variable &base", "key a", "number 1", "key child", "variable *base", "key n", "attribute !!int", "number 3",
            ])
    }

    @Test func documentMarkerAndCommentLine() {
        #expect(coloredText("---\n# c\nk: v", as: .yaml) == ["comment # c", "key k"])
    }
}

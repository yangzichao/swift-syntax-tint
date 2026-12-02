import SyntaxTint
import Testing

struct YAMLTests {
    @Test func keysListItemsAndQuotedKeys() {
        #expect(
            coloredText("name: tint\nlist:\n  - a: 1\n  - b\nurl: http://x#y # c\n\"q\": yes", as: .yaml) == [
                "key name", "key list", "key a", "number 1", "key url", "comment # c", #"key "q""#, "literal yes",
            ])
    }

    @Test func onlyAColonBeforeASpaceOrTheEndEndsAKey() {
        #expect(coloredText("a:b: 1\nc:", as: .yaml) == ["key a:b", "number 1", "key c"])
    }

    @Test func commentLineWithAColonStaysAComment() {
        #expect(coloredText("# note: x\nk: v", as: .yaml) == ["comment # note: x", "key k"])
    }

    @Test func numberSignEndsAKeyOnlyAfterASpace() {
        #expect(coloredText("a #b: 1", as: .yaml) == ["comment #b: 1"])
        #expect(coloredText("a# b: 1", as: .yaml) == ["key a# b", "number 1"])
    }

    @Test func hyphenWithoutASpaceAfterItStartsAKey() {
        #expect(coloredText("x: 1\n-a: 2", as: .yaml) == ["key x", "number 1", "key -a", "number 2"])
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
        #expect(coloredText("a: |+\n  b: 1", as: .yaml) == ["key a", "string   b: 1"])
        #expect(coloredText("a: |2\n  b: 1", as: .yaml) == ["key a", "string   b: 1"])
        #expect(coloredText("a: | \t\n  b: 1", as: .yaml) == ["key a", "string   b: 1"])
    }

    @Test func oneSpaceOfIndentPastALaterKeyIsEnoughForABlockScalar() {
        #expect(
            coloredText("a: 1\nb: |\n x: 1\nc: 2", as: .yaml) == [
                "key a", "number 1", "key b", "string  x: 1", "key c", "number 2",
            ])
    }

    @Test func blockScalarWithoutIndentedLinesLeavesTheNextKey() {
        #expect(coloredText("a: |\nb: 1", as: .yaml) == ["key a", "key b", "number 1"])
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

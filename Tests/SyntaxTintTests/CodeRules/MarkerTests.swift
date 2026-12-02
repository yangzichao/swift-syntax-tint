import SyntaxTint
import Testing

struct MarkerTests {
    @Test func attributesStartWithTheirMark() {
        #expect(
            coloredText("@MainActor final class A {}", as: .swift) == ["attribute @MainActor", "keyword final", "keyword class", "type A"])
        #expect(coloredText("#if DEBUG", as: .swift) == ["attribute #if", "type DEBUG"])
    }

    @Test func pythonDecoratorTakesItsDots() {
        #expect(
            coloredText("@functools.cache\ndef f(): pass", as: .python) == [
                "attribute @functools.cache", "keyword def", "function f", "keyword pass",
            ])
    }

    @Test func pythonDecoratorLeavesAPeriodWithoutANameAfterIt() {
        #expect(coloredText("@cache.\ndef f(): pass", as: .python) == ["attribute @cache", "keyword def", "function f", "keyword pass"])
    }

    @Test func swiftAttributeLeavesTheMemberAfterIt() {
        #expect(
            coloredText("let name = #function.dropLast(2)", as: .swift) == [
                "keyword let", "attribute #function", "function dropLast", "number 2",
            ])
    }

    @Test func markRightAfterAWordIsNotAnAttribute() {
        #expect(coloredText("x = a@b @ c", as: .python).isEmpty)
    }

    @Test func rustAttributeRunsToItsClosingBracket() {
        #expect(coloredText("#[cfg(all(a, b))] fn f()", as: .rust) == ["attribute #[cfg(all(a, b))]", "keyword fn", "function f"])
        #expect(
            coloredText("#[derive(\n    Debug,\n)]\nstruct A;", as: .rust) == [
                "attribute #[derive(\n    Debug,\n)]", "keyword struct", "type A",
            ])
    }

    @Test func attributeRightAfterAnotherIsItsOwn() {
        #expect(coloredText("#[inline]#[must_use]", as: .rust) == ["attribute #[inline]", "attribute #[must_use]"])
    }

    @Test func rubySymbolRightBeforeACommentLeavesIt() {
        #expect(coloredText("x = :ok#done", as: .ruby) == ["literal :ok", "comment #done"])
    }

    @Test func markRightAfterAWordIsNotAVariable() {
        #expect(coloredText("f: a*b&c", as: .yaml) == ["key f"])
    }

    @Test func variablesAtTheLineEndLeaveTheNextKey() {
        #expect(coloredText("A=${B}\nC=$D\nE=1", as: .dotEnv) == ["key A", "variable ${B}", "key C", "variable $D", "key E", "number 1"])
    }

    @Test func tagAtTheLineEndLeavesTheNextKey() {
        #expect(coloredText("a: !!str\nb: 1", as: .yaml) == ["key a", "attribute !!str", "key b", "number 1"])
    }

    @Test func shellVariables() {
        #expect(
            coloredText(#"echo "$HOME" ${PATH:-${X}} $1 $? $name"#, as: .shell) == [
                #"string "$HOME""#, "variable ${PATH:-${X}}", "variable $1", "variable $?", "variable $name",
            ])
    }

    @Test func bracedVariableStopsAtTheLineBreak() {
        #expect(coloredText("${unclosed\nnext", as: .shell) == ["variable ${unclosed"])
    }

    @Test func rubyVariables() {
        #expect(coloredText("@name = @@count + $stdout", as: .ruby) == ["variable @name", "variable @@count", "variable $stdout"])
    }

    @Test func makeVariables() {
        #expect(coloredText("\t$(CC) -o $@ $<", as: .makefile) == ["variable $(CC)", "variable $@", "variable $<"])
    }
}

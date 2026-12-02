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

    @Test func markRightAfterAWordIsNotAnAttribute() {
        #expect(coloredText("x = a@b @ c", as: .python).isEmpty)
    }

    @Test func rustAttributeRunsToItsClosingBracket() {
        #expect(coloredText("#[cfg(all(a, b))] fn f()", as: .rust) == ["attribute #[cfg(all(a, b))]", "keyword fn", "function f"])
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

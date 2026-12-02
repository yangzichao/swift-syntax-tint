import SyntaxTint
import Testing

struct WordTests {
    @Test func functionKeywordNamesTheNextWord() {
        #expect(coloredText("func load() {}", as: .swift) == ["keyword func", "function load"])
    }

    @Test func typeKeywordNamesTheNextWord() {
        #expect(coloredText("struct point: Equatable {}", as: .swift) == ["keyword struct", "type point", "type Equatable"])
    }

    @Test func laterKeywordReplacesAPendingName() {
        #expect(coloredText("class func make()", as: .swift) == ["keyword class", "keyword func", "function make"])
    }

    @Test func pendingNameGoesToTheLastPartOfADottedName() {
        #expect(coloredText("def self.call", as: .ruby) == ["keyword def", "literal self", "function call"])
        #expect(coloredText("fun String.shout()", as: .kotlin) == ["keyword fun", "type String", "function shout"])
    }

    @Test func punctuationOtherThanAPeriodDropsAPendingName() {
        #expect(coloredText("func (r *T) name()", as: .go) == ["keyword func", "function name"])
    }

    @Test func numberStringOrMarkAfterANamingKeywordDropsThePendingName() {
        #expect(coloredText("def 1 y", as: .ruby) == ["keyword def", "number 1"])
        #expect(coloredText("def 'a' y", as: .ruby) == ["keyword def", "string 'a'"])
        #expect(coloredText("def $x y", as: .ruby) == ["keyword def", "variable $x"])
    }

    @Test func wordBeforeAParenthesisIsAFunction() {
        #expect(coloredText("print(x)", as: .python) == ["function print"])
    }

    @Test func capitalizedCallIsATypeWhereTypesAreCalledToConstruct() {
        #expect(coloredText("Text(title).padding(8)", as: .swift) == ["type Text", "function padding", "number 8"])
        #expect(coloredText("Console.WriteLine(x)", as: .cSharp) == ["type Console", "function WriteLine"])
    }

    @Test func upperCaseWordIsALiteralWhereConstantsAreUpperCase() {
        #expect(coloredText("int n = MAX_SIZE + T + PI;", as: .c) == ["type int", "literal MAX_SIZE", "literal PI"])
    }

    @Test func keywordAfterAPeriodNamesAMember() {
        #expect(coloredText("promise.catch(e); options.default", as: .javaScript) == ["function catch"])
        #expect(coloredText("export default f(...args)", as: .javaScript) == ["keyword export", "keyword default", "function f"])
        #expect(coloredText("[...new Set(a)]", as: .javaScript) == ["keyword new", "type Set"])
    }

    @Test func rustMacroIsAFunctionButInequalityIsNot() {
        #expect(coloredText(#"println!("{}", x); x!=y"#, as: .rust) == ["function println", #"string "{}""#])
    }

    @Test func rubyWordBeforeAColonIsAKeyButAScopeIsNot() {
        #expect(
            coloredText("foo(name: 1, A::B, :ok, x.empty?)", as: .ruby) == [
                "function foo", "key name", "number 1", "type A", "type B", "literal :ok",
            ])
    }

    @Test func dockerfileInstructionsAreKeywordsOnlyAtTheLineStart() {
        #expect(coloredText("FROM alpine AS build\nrun echo from", as: .dockerfile) == ["keyword FROM", "keyword run"])
    }

    @Test func shellCallInsideBuildFilesIsNotAFunction() {
        #expect(coloredText("RUN main() { :; }", as: .dockerfile) == ["keyword RUN"])
        #expect(coloredText("\tmain() { :; }", as: .makefile).isEmpty)
    }

    @Test func dockerfileInstructionAfterOnbuildIsAKeyword() {
        #expect(coloredText("ONBUILD RUN make", as: .dockerfile) == ["keyword ONBUILD", "keyword RUN"])
    }

    @Test func wordsMatchCaseOutsideCaseInsensitiveLanguages() {
        #expect(coloredText("t = true; n = None", as: .python) == ["literal None"])
    }

    @Test func sqlKeywordsIgnoreCase() {
        #expect(
            coloredText("SELECT id FROM users where id = 1", as: .sql) == ["keyword SELECT", "keyword FROM", "keyword where", "number 1"])
    }

    @Test func javaScriptNamesMayStartWithADollarSign() {
        #expect(coloredText("$el.on()", as: .javaScript) == ["function on"])
    }

    @Test func shellOptionIsOneWord() {
        #expect(coloredText("helm upgrade --set x=1 --wait", as: .shell) == ["number 1"])
    }

    @Test func deleteCharacterIsNotPartOfAWord() {
        #expect(coloredText("\u{7F}let", as: .swift) == ["keyword let"])
    }
}

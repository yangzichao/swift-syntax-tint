import SyntaxTint
import Testing

struct LineLeadingTests {
    @Test func directiveAndItsHeader() {
        #expect(
            coloredText("#include <stdio.h>\n#define MAX 10\na # b", as: .c) == [
                "attribute #include", "string <stdio.h>", "attribute #define", "literal MAX", "number 10",
            ])
    }

    @Test func tomlSectionsAndKeys() {
        #expect(
            coloredText("[package]\nname = \"tint\"\n[[bin]]\nversion.major = 1 # c", as: .toml) == [
                "type [package]", "key name", #"string "tint""#, "type [[bin]]", "key version.major", "number 1", "comment # c",
            ])
    }

    @Test func arrayOnItsOwnLineIsNotASection() {
        #expect(coloredText("a = [\n  [1, 2],\n]", as: .toml) == ["key a", "number 1", "number 2"])
    }

    @Test func iniSectionsKeysAndComments() {
        #expect(
            coloredText("; c\n[core]\neditor = vim\nenabled = true\ncolor=#fff", as: .ini) == [
                "comment ; c", "type [core]", "key editor", "key enabled", "literal true", "key color",
            ])
    }

    @Test func shellAssignmentsButNotComparisons() {
        #expect(
            coloredText("export PATH=/bin\nname=x\nx==y\nexport", as: .shell) == [
                "keyword export", "key PATH", "key name", "keyword export",
            ])
    }

    @Test func makeAssignmentsTargetsAndConditionals() {
        #expect(
            coloredText("CC := clang\nall: build test\n\tcc -o app\n.PHONY: all\nifeq ($(A),1)", as: .makefile) == [
                "key CC", "function all", "function .PHONY", "keyword ifeq", "variable $(A)", "number 1",
            ])
    }

    @Test func dotEnvKeysValuesAndReferences() {
        #expect(
            coloredText("export API_KEY=\"x\" # c\nURL=${HOST}/api", as: .dotEnv) == [
                "keyword export", "key API_KEY", #"string "x""#, "comment # c", "key URL", "variable ${HOST}",
            ])
    }
}

import SyntaxTint

extension LanguageSample {
    static let cFamilySamples: [Self] = [
        Self(
            language: .c,
            source: """
                #include "card.h"
                typedef struct card { int count; } card_t;
                static const char *name = "c"; /* note */
                int main(void) { return printf("%d\\n", MAX_COUNT) > 0 ? 'y' : NULL; }
                """,
            expected: [
                "attribute #include",
                "string \"card.h\"",
                "keyword typedef",
                "keyword struct",
                "type card",
                "type int",
                "keyword static",
                "keyword const",
                "type char",
                "string \"c\"",
                "comment /* note */",
                "type int",
                "function main",
                "type void",
                "keyword return",
                "function printf",
                "string \"%d\\n\"",
                "literal MAX_COUNT",
                "number 0",
                "string \'y\'",
                "literal NULL",
            ]),
        Self(
            language: .cPlusPlus,
            source: """
                namespace ui {
                template <typename T> class Box final {
                    std::vector<T> items;
                    auto Size() const noexcept -> size_t { return items.size(); }
                };
                }
                """,
            expected: [
                "keyword namespace",
                "type ui",
                "keyword template",
                "keyword typename",
                "type T",
                "keyword class",
                "type Box",
                "keyword final",
                "type T",
                "keyword auto",
                "function Size",
                "keyword const",
                "keyword noexcept",
                "type size_t",
                "keyword return",
                "function size",
            ]),
        Self(
            language: .cSharp,
            source: """
                #region Cards
                public sealed record Card(string Title) {
                    public async Task<int> CountAsync() => await Db.CountAsync($"{Title}", @"C:\\x");
                }
                """,
            expected: [
                "attribute #region",
                "type Cards",
                "keyword public",
                "keyword sealed",
                "keyword record",
                "type Card",
                "type string",
                "type Title",
                "keyword public",
                "keyword async",
                "type Task",
                "type int",
                "function CountAsync",
                "keyword await",
                "type Db",
                "function CountAsync",
                "string $\"{Title}\"",
                "string @\"C:\\x\"",
            ]),
    ]
}

import SyntaxTint

extension LanguageSample {
    static let systemsSamples: [Self] = [
        Self(
            language: .go,
            source: """
                package cards
                type Card struct { Title string `json:"title"` }
                func (c *Card) Show() error { return fmt.Errorf("card %q", c.Title) }
                """,
            expected: [
                "keyword package",
                "keyword type",
                "type Card",
                "keyword struct",
                "type string",
                "string `json:\"title\"`",
                "keyword func",
                "function Show",
                "type error",
                "keyword return",
                "function Errorf",
                "string \"card %q\"",
            ]),
        Self(
            language: .rust,
            source: """
                #[derive(Debug)]
                pub struct Card<'a> { title: &'a str }
                impl Card<'_> { pub fn show(&self) -> Option<u32> { println!("{}", self.title); Some(1) } }
                """,
            expected: [
                "attribute #[derive(Debug)]",
                "keyword pub",
                "keyword struct",
                "type Card",
                "type str",
                "keyword impl",
                "type Card",
                "keyword pub",
                "keyword fn",
                "function show",
                "literal self",
                "type Option",
                "type u32",
                "function println",
                "string \"{}\"",
                "literal self",
                "type Some",
                "number 1",
            ]),
    ]
}

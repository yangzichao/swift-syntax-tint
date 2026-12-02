import SyntaxTint

extension LanguageSample {
    static let dataSamples: [Self] = [
        Self(
            language: .sql,
            source: """
                CREATE TABLE cards (id INTEGER PRIMARY KEY, title TEXT NOT NULL);
                SELECT count(*) FROM cards WHERE title LIKE 'a%'; -- c
                """,
            expected: [
                "keyword CREATE",
                "keyword TABLE",
                "type INTEGER",
                "keyword PRIMARY",
                "keyword KEY",
                "type TEXT",
                "keyword NOT",
                "literal NULL",
                "keyword SELECT",
                "function count",
                "keyword FROM",
                "keyword WHERE",
                "keyword LIKE",
                "string \'a%\'",
                "comment -- c",
            ]),
        Self(
            language: .json,
            source: """
                { "title": "card", "count": 2, "tags": [true, null], "price": -1.5e3 }
                """,
            expected: [
                "key \"title\"",
                "string \"card\"",
                "key \"count\"",
                "number 2",
                "key \"tags\"",
                "literal true",
                "literal null",
                "key \"price\"",
                "number -1.5e3",
            ]),
        Self(
            language: .yaml,
            source: """
                on:
                  push:
                    branches: [main]
                jobs:
                  test:
                    runs-on: macos-15
                    steps:
                      - uses: actions/checkout@v4
                      - run: |
                          make verify
                """,
            expected: [
                "key on",
                "key push",
                "key branches",
                "key jobs",
                "key test",
                "key runs-on",
                "key steps",
                "key uses",
                "key run",
                "string           make verify",
            ]),
        Self(
            language: .toml,
            source: """
                [dependencies]
                serde = { version = "1.0", features = ["derive"] }
                edition = '2021' # pinned
                """,
            expected: [
                "type [dependencies]",
                "key serde",
                "key version",
                "string \"1.0\"",
                "key features",
                "string \"derive\"",
                "key edition",
                "string \'2021\'",
                "comment # pinned",
            ]),
        Self(
            language: .ini,
            source: """
                [user]
                  name = Card Bot
                  email = "bot@example.com"
                """,
            expected: [
                "type [user]",
                "key name",
                "key email",
                "string \"bot@example.com\"",
            ]),
        Self(
            language: .dotEnv,
            source: """
                # local
                DATABASE_URL="postgres://localhost/${DB_NAME}"
                DEBUG=true
                """,
            expected: [
                "comment # local",
                "key DATABASE_URL",
                "string \"postgres://localhost/${DB_NAME}\"",
                "key DEBUG",
            ]),
        Self(
            language: .protocolBuffers,
            source: """
                syntax = "proto3";
                message Card { string title = 1; repeated int32 counts = 2; }
                service Cards { rpc Show(Card) returns (Card); }
                """,
            expected: [
                "keyword syntax",
                "string \"proto3\"",
                "keyword message",
                "type Card",
                "type string",
                "number 1",
                "keyword repeated",
                "type int32",
                "number 2",
                "keyword service",
                "type Cards",
                "keyword rpc",
                "function Show",
                "type Card",
                "keyword returns",
                "type Card",
            ]),
        Self(
            language: .xml,
            source: """
                <?xml version="1.0" encoding="UTF-8"?>
                <plist version="1.0"><dict><key>Name</key><string>Card</string></dict></plist>
                """,
            expected: [
                "attribute <?xml version=\"1.0\" encoding=\"UTF-8\"?>",
                "tag plist",
                "key version",
                "string \"1.0\"",
                "tag dict",
                "tag key",
                "tag key",
                "tag string",
                "tag string",
                "tag dict",
                "tag plist",
            ]),
    ]
}

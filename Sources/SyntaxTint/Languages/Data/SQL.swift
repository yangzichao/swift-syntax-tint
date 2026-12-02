extension SyntaxLanguage {
    /// SQL, from files such as `.sql`, `.psql`, and `.sqlite`.
    public static let sql = SyntaxLanguage(
        id: "sql", name: "SQL", fileExtensions: ["sql", "ddl", "dml", "psql", "pgsql", "mysql", "sqlite"],
        codeBlockNames: ["sql", "postgres", "postgresql", "psql", "pgsql", "mysql", "sqlite", "plsql", "tsql"],
        grammar: .code(.sql))
}

extension CodeGrammar {
    static let sql = CodeGrammar(
        lineComments: [.doubleHyphen],
        blockComments: [.slashStar],
        strings: [StringDelimiter("'", escape: nil, spansLines: true), StringDelimiter("\"", escape: nil), .backtickRaw],
        words: WordTable(
            keywords: [
                "add", "all", "alter", "analyze", "and", "any", "as", "asc", "begin", "between", "by", "cascade", "case", "check",
                "column", "commit", "constraint", "create", "cross", "database", "declare", "default", "delete", "desc",
                "distinct", "do", "drop", "else", "end", "except", "exists", "explain", "foreign", "from", "full", "function",
                "grant", "group", "having", "if", "ilike", "in", "index", "inner", "insert", "intersect", "into", "is", "join",
                "key", "language", "left", "like", "limit", "materialized", "natural", "not", "offset", "on", "or", "order",
                "outer", "over", "partition", "primary", "procedure", "recursive", "references", "replace", "returning",
                "returns", "revoke", "right", "rollback", "schema", "select", "set", "table", "temp", "temporary", "then",
                "transaction", "trigger", "truncate", "union", "unique", "update", "using", "vacuum", "values", "view", "when",
                "where", "window", "with",
            ],
            literals: ["null", "true", "false"],
            types: [
                "bigint", "bigserial", "blob", "bool", "boolean", "bytea", "char", "date", "decimal", "double", "float",
                "int", "integer", "interval", "json", "jsonb", "numeric", "precision", "real", "serial", "smallint", "text",
                "time", "timestamp", "timestamptz", "tinyint", "uuid", "varchar",
            ],
            ignoresCase: true),
        variableMarkers: [.word("@")])
}

extension SyntaxLanguage {
    /// Protocol Buffers, from `.proto` files.
    public static let protocolBuffers = SyntaxLanguage(
        id: "protobuf", name: "Protocol Buffers", fileExtensions: ["proto"], codeBlockNames: ["protobuf", "proto", "proto3"],
        grammar: .code(.protocolBuffers))
}

extension CodeGrammar {
    static let protocolBuffers = CodeGrammar(
        lineComments: [.doubleSlash],
        blockComments: [.slashStar],
        strings: [.doubleQuoted, .singleQuoted],
        words: WordTable(
            functionNamers: ["rpc"],
            typeNamers: ["message", "enum", "service", "oneof", "extend"],
            keywords: [
                "edition", "extensions", "group", "import", "map", "max", "option", "optional", "package", "public", "repeated",
                "required", "reserved", "returns", "stream", "syntax", "to", "weak",
            ],
            literals: ["true", "false"],
            types: [
                "bool", "bytes", "double", "fixed32", "fixed64", "float", "int32", "int64", "sfixed32", "sfixed64", "sint32",
                "sint64", "string", "uint32", "uint64",
            ]),
        capitalizedWords: .types)
}

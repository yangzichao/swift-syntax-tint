extension SyntaxLanguage {
    /// The language a Markdown code block's info string names, such as `swift` after the opening backticks, or
    /// `{.python}`. A file extension such as `rs` or `py` works too.
    public static func forCodeBlock(info: String) -> SyntaxLanguage? {
        let name = info.drop { $0.isWhitespace || $0 == "{" || $0 == "." }
            .prefix { !$0.isWhitespace && $0 != "{" && $0 != "}" && $0 != "," }
            .lowercased()
        return LanguageLookup.byCodeBlockName[name]
    }
}

extension SyntaxLanguage {
    /// XML, from files such as `.xml`, `.plist`, `.svg`, `.storyboard`, and `.csproj`.
    public static let xml = SyntaxLanguage(
        id: "xml", name: "XML",
        fileExtensions: [
            "xml", "plist", "svg", "xib", "storyboard", "entitlements", "xcscheme", "xcworkspacedata", "xsd", "xsl", "xslt",
            "rss", "atom", "csproj", "fsproj", "vbproj", "props", "targets", "nuspec", "resx", "xaml", "wsdl", "gpx", "kml",
        ],
        codeBlockNames: ["xml", "plist", "svg", "xsd", "xsl", "xslt", "rss", "atom", "xaml"], grammar: .markup(MarkupGrammar()))
}

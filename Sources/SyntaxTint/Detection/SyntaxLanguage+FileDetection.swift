extension SyntaxLanguage {
    /// The language of a file, found by its whole name, such as `Makefile`, then by how its name starts, such as
    /// `Dockerfile.dev`, then by its extension, then by the interpreter that `firstLine` names after `#!`.
    ///
    /// - Parameters:
    ///   - fileName: The file's name, or a path whose last component is its name.
    ///   - firstLine: The file's first line, for scripts whose name has no extension.
    /// - Returns: The language, or `nil` when nothing matches.
    public static func forFile(named fileName: String, firstLine: String? = nil) -> SyntaxLanguage? {
        let name = fileName.split(separator: "/").last.map(String.init) ?? fileName
        if let language = LanguageLookup.byFileName[name] { return language }
        if let language = LanguageLookup.byFileNamePrefix.first(where: { name.hasPrefix($0.0) })?.1 { return language }
        if let dot = name.lastIndex(of: "."), dot != name.startIndex,
            let language = LanguageLookup.byFileExtension[name[name.index(after: dot)...].lowercased()]
        {
            return language
        }
        return firstLine.flatMap(ShebangLine.init).flatMap { LanguageLookup.byInterpreter[$0.interpreterName] }
    }
}

import Foundation

struct SourceFiles {
    private static let folder = "Sources"
    private static let foldersWithoutEmptiedStrings = ["/Languages/"]

    let contents: [String: [UInt8]]

    init(packageRoot: String) throws {
        let sourcesRoot = packageRoot + "/" + Self.folder
        let paths = FileManager.default.enumerator(atPath: sourcesRoot)?.compactMap { $0 as? String } ?? []
        var contentsByFile: [String: [UInt8]] = [:]
        for path in paths where path.hasSuffix(".swift") {
            contentsByFile[Self.folder + "/" + path] = try Array(Data(contentsOf: URL(fileURLWithPath: sourcesRoot + "/" + path)))
        }
        contents = contentsByFile
    }

    var mutants: [Mutant] {
        contents.keys.sorted().flatMap { file -> [Mutant] in
            guard let source = String(validating: contents[file] ?? [], as: UTF8.self) else { return [] }
            return MutantFinder.mutants(
                inFile: file, source: source, emptiesStrings: !Self.foldersWithoutEmptiedStrings.contains(where: file.contains))
        }
    }
}

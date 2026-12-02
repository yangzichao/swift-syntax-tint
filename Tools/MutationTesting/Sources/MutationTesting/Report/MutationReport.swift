import Foundation

struct MutationReport {
    private static let percent = 100.0

    let outcomes: [MutantOutcome]

    var summary: String {
        let viable = outcomes.count - count(.unviable)
        let caught = count(.killed) + count(.timedOut)
        let score = viable == 0 ? Self.percent : Double(caught) * Self.percent / Double(viable)
        return "\(outcomes.count) mutants: \(count(.killed)) killed, \(count(.timedOut)) timed out, \(count(.survived)) survived, "
            + "\(count(.unviable)) did not compile. Score \(score.formatted(.number.precision(.fractionLength(1))))%."
    }

    var markdown: String {
        var lines = ["# Mutation testing", "", summary]
        let survivorsByFile = Dictionary(grouping: outcomes.filter { $0.status == .survived }, by: \.mutant.file)
        if !survivorsByFile.isEmpty { lines += ["", "## Survivors"] }
        for file in survivorsByFile.keys.sorted() {
            lines += ["", "### \(file)", ""]
            lines += (survivorsByFile[file] ?? []).map { "- \($0.mutant.line):\($0.mutant.column) \($0.mutant.summary)" }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    func write(to directory: String, named name: String) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(outcomes).write(to: URL(fileURLWithPath: directory + "/\(name).json"))
        try Data(markdown.utf8).write(to: URL(fileURLWithPath: directory + "/\(name).md"))
    }

    static func survivors(inResultsAt path: String) throws -> [Mutant] {
        try JSONDecoder().decode([MutantOutcome].self, from: Data(contentsOf: URL(fileURLWithPath: path)))
            .filter { $0.status == .survived }
            .map(\.mutant)
    }

    private func count(_ status: MutantOutcome.Status) -> Int {
        outcomes.count { $0.status == status }
    }
}

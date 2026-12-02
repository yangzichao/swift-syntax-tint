import Foundation

enum MutationTestCommand {
    static func run() throws {
        let options = try MutationTestOptions.parse(Array(CommandLine.arguments.dropFirst()))
        if options.showsUsageOnly {
            Progress.say(MutationTestOptions.usage)
            return
        }
        let sources = try SourceFiles(packageRoot: options.packageRoot)
        let mutants = try chosenMutants(from: sources, options: options)
        if options.listsMutantsOnly {
            for mutant in mutants { Progress.say("\(mutant.location) \(mutant.summary)") }
            Progress.say("\(mutants.count) mutants.")
            return
        }
        Progress.say("Testing \(mutants.count) mutants with \(options.workerCount) workers.")
        try? FileManager.default.removeItem(atPath: options.unconfirmedFailureLogDirectory)
        let workers = (1...options.workerCount).map { number in
            MutantWorker(
                packageRoot: options.packageRoot, root: options.outputDirectory + "/worker-\(number)", testStages: options.testStages,
                unconfirmedFailureLogDirectory: options.unconfirmedFailureLogDirectory)
        }
        let outcomes = try WorkerPool(workers: workers, originalSources: sources.contents).outcomes(of: mutants)
        let report = MutationReport(outcomes: outcomes)
        try report.write(to: options.outputDirectory, named: options.reportName)
        Progress.say(report.summary)
        Progress.say("Survivors: \(options.outputDirectory)/\(options.reportName).md")
    }

    private static func chosenMutants(from sources: SourceFiles, options: MutationTestOptions) throws -> [Mutant] {
        let candidates = try options.survivorsOf.map(MutationReport.survivors(inResultsAt:)) ?? sources.mutants
        let current = candidates.filter { $0.matches(sources.contents[$0.file] ?? []) }
        if current.count < candidates.count {
            Progress.say("Left out \(candidates.count - current.count) mutants whose source has changed since the report.")
        }
        let chosen = current.filter { mutant in options.onlyPaths.isEmpty || options.onlyPaths.contains(where: mutant.file.contains) }
        return options.limit.map { Array(chosen.prefix($0)) } ?? chosen
    }
}

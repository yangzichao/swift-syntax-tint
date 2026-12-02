import Foundation

struct MutantWorker: Sendable {
    enum PreparationFailure: Error, CustomStringConvertible {
        case stepFailed(String, logPath: String)

        var description: String {
            switch self {
            case .stepFailed(let step, let logPath): "\(step) failed before any mutant ran; see \(logPath)"
            }
        }
    }

    private static let copyTimeoutSeconds = 120
    private static let buildTimeoutSeconds = 900

    let packageRoot: String
    let root: String
    let testStages: [TestStage]

    private var buildLogPath: String { root + "/build.log" }
    private var testLogPath: String { root + "/test.log" }

    func prepare() throws -> [Duration] {
        try FileManager.default.createDirectory(atPath: root, withIntermediateDirectories: true)
        let copy = ChildProcess(
            arguments: [
                "rsync", "--archive", "--delete", "--exclude", "/.build", "--exclude", "/.swiftpm", "--exclude", "/.git",
                "--exclude", "/Tools", "--exclude", "*.log", packageRoot + "/", root + "/",
            ],
            directory: packageRoot, logPath: root + ".copy.log")
        guard try copy.run(timeout: .seconds(Self.copyTimeoutSeconds)).succeeded else {
            throw PreparationFailure.stepFailed("Copying the package", logPath: copy.logPath)
        }
        guard try build().succeeded else { throw PreparationFailure.stepFailed("Building the tests", logPath: buildLogPath) }
        return try testStages.map { stage in
            let baseline = try test(stage, timeout: .seconds(Self.buildTimeoutSeconds))
            guard baseline.succeeded else { throw PreparationFailure.stepFailed("Running the \(stage.name)", logPath: testLogPath) }
            return baseline.duration
        }
    }

    func status(of mutant: Mutant, originalSource: [UInt8], testTimeouts: [Duration]) throws -> MutantOutcome.Status {
        let path = root + "/" + mutant.file
        try Data(mutant.applied(to: originalSource)).write(to: URL(fileURLWithPath: path))
        defer { try? Data(originalSource).write(to: URL(fileURLWithPath: path)) }
        guard try build().succeeded else { return .unviable }
        for (stage, timeout) in zip(testStages, testTimeouts) {
            let result = try test(stage, timeout: timeout)
            if result.timedOut { return .timedOut }
            if !result.succeeded { return .killed }
        }
        return .survived
    }

    private func build() throws -> ChildProcess.Result {
        try ChildProcess(arguments: ["swift", "build", "--build-tests"], directory: root, logPath: buildLogPath)
            .run(timeout: .seconds(Self.buildTimeoutSeconds))
    }

    private func test(_ stage: TestStage, timeout: Duration) throws -> ChildProcess.Result {
        try ChildProcess(arguments: ["swift", "test", "--skip-build"] + stage.arguments, directory: root, logPath: testLogPath)
            .run(timeout: timeout)
    }
}

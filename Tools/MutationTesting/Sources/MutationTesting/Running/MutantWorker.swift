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
    let unconfirmedFailureLogDirectory: String

    private var buildLogPath: String { root + "/build.log" }
    private var testLogPath: String { root + "/test.log" }
    private var rerunLogPath: String { root + "/rerun.log" }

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
            let baseline = try test(stage, timeout: .seconds(Self.buildTimeoutSeconds), logPath: testLogPath)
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
            let result = try confirmedResult(of: stage, for: mutant, timeout: timeout)
            if result.timedOut { return .timedOut }
            if !result.succeeded { return .killed }
        }
        return .survived
    }

    private func build() throws -> ChildProcess.Result {
        try ChildProcess(arguments: ["swift", "build", "--build-tests"], directory: root, logPath: buildLogPath)
            .run(timeout: .seconds(Self.buildTimeoutSeconds))
    }

    private func confirmedResult(of stage: TestStage, for mutant: Mutant, timeout: Duration) throws -> ChildProcess.Result {
        let first = try test(stage, timeout: timeout, logPath: testLogPath)
        guard !first.succeeded, stage.confirmsFailuresByRerunning else { return first }
        let rerun = try test(stage, timeout: timeout, logPath: rerunLogPath)
        if rerun.succeeded { try keepUnconfirmedFailureLog(of: mutant, stage: stage) }
        return rerun
    }

    private func keepUnconfirmedFailureLog(of mutant: Mutant, stage: TestStage) throws {
        try FileManager.default.createDirectory(atPath: unconfirmedFailureLogDirectory, withIntermediateDirectories: true)
        let keptLogPath = unconfirmedFailureLogDirectory + "/" + mutant.location.replacing(/[\/:]/, with: "-") + ".log"
        try FileManager.default.copyItem(atPath: testLogPath, toPath: keptLogPath)
        Progress.say(
            "\(mutant.location) failed the \(stage.name) once and passed the rerun, which decides; the failing log is \(keptLogPath)")
    }

    private func test(_ stage: TestStage, timeout: Duration, logPath: String) throws -> ChildProcess.Result {
        try ChildProcess(arguments: ["swift", "test", "--skip-build"] + stage.arguments, directory: root, logPath: logPath)
            .run(timeout: timeout)
    }
}

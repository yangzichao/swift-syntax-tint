import Dispatch
import Synchronization

struct WorkerPool {
    private static let shortestTestTimeoutSeconds = 15
    private static let testTimeoutPerBaseline = 4

    let workers: [MutantWorker]
    let originalSources: [String: [UInt8]]

    func outcomes(of mutants: [Mutant]) throws -> [MutantOutcome] {
        let baselines = try prepareWorkers()
        let testTimeouts = (workers.first?.testStages.indices ?? 0..<0).map { stage in
            max(.seconds(Self.shortestTestTimeoutSeconds), (baselines.map { $0[stage] }.max() ?? .zero) * Self.testTimeoutPerBaseline)
        }
        for (stage, timeout) in zip(workers.first?.testStages ?? [], testTimeouts) {
            Progress.say("The \(stage.name) time out after \(timeout.formattedSeconds).")
        }
        let queue = MutantQueue(mutants: mutants)
        let failures = Mutex<[String]>([])
        DispatchQueue.concurrentPerform(iterations: workers.count) { index in
            do {
                try run(workers[index], on: queue, testTimeouts: testTimeouts)
            } catch {
                failures.withLock { $0.append("\(error)") }
            }
        }
        if let failure = failures.withLock({ $0.first }) { throw RunFailure(description: failure) }
        return queue.outcomes
    }

    private func prepareWorkers() throws -> [[Duration]] {
        let baselines = Mutex<[Result<[Duration], any Error>]>([])
        DispatchQueue.concurrentPerform(iterations: workers.count) { index in
            let baseline = Result { try workers[index].prepare() }
            baselines.withLock { $0.append(baseline) }
        }
        return try baselines.withLock { $0 }.map { try $0.get() }
    }

    private func run(_ worker: MutantWorker, on queue: MutantQueue, testTimeouts: [Duration]) throws {
        while let mutant = queue.nextMutant() {
            let start = ContinuousClock.now
            let source = originalSources[mutant.file] ?? []
            let status = try worker.status(of: mutant, originalSource: source, testTimeouts: testTimeouts)
            let finished = queue.record(MutantOutcome(mutant: mutant, status: status))
            Progress.say(
                "[\(finished)/\(queue.mutants.count)] \(status.rawValue) \(mutant.file):\(mutant.line):\(mutant.column) "
                    + "\(mutant.summary) (\((ContinuousClock.now - start).formattedSeconds))")
        }
    }
}

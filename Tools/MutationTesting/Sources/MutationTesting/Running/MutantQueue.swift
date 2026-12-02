import Synchronization

final class MutantQueue: Sendable {
    private struct State {
        var nextIndex = 0
        var outcomes: [MutantOutcome] = []
    }

    let mutants: [Mutant]
    private let state = Mutex(State())

    init(mutants: [Mutant]) {
        self.mutants = mutants
    }

    var outcomes: [MutantOutcome] {
        state.withLock { state in
            state.outcomes.sorted { ($0.mutant.file, $0.mutant.byteRange.lowerBound) < ($1.mutant.file, $1.mutant.byteRange.lowerBound) }
        }
    }

    func nextMutant() -> Mutant? {
        state.withLock { state in
            guard state.nextIndex < mutants.count else { return nil }
            defer { state.nextIndex += 1 }
            return mutants[state.nextIndex]
        }
    }

    func record(_ outcome: MutantOutcome) -> Int {
        state.withLock { state in
            state.outcomes.append(outcome)
            return state.outcomes.count
        }
    }
}

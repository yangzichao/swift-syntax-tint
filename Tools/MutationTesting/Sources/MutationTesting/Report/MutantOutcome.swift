struct MutantOutcome: Codable, Sendable {
    enum Status: String, Codable, Sendable {
        case killed = "killed"
        case timedOut = "timed out"
        case survived = "survived"
        case unviable = "did not compile"
    }

    let mutant: Mutant
    let status: Status
}

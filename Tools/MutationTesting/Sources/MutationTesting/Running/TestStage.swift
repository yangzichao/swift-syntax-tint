struct TestStage: Sendable {
    let name: String
    let arguments: [String]
    var confirmsFailuresByRerunning = false

    static func stages(skipping skippedSuites: [String], slowSuites: [String]) -> [Self] {
        let skips = skippedSuites.flatMap { ["--skip", $0] }
        guard !slowSuites.isEmpty else { return [Self(name: "tests", arguments: skips)] }
        return [
            Self(name: "quick tests", arguments: skips + slowSuites.flatMap { ["--skip", $0] }),
            Self(
                name: "slow tests", arguments: skips + ["--filter", slowSuites.joined(separator: "|")], confirmsFailuresByRerunning: true),
        ]
    }
}

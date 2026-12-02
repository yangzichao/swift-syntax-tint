import Foundation

struct MutationTestOptions {
    enum Problem: Error, CustomStringConvertible {
        case missingValue(String)
        case notANumber(String, option: String)
        case unknownOption(String)

        var description: String {
            switch self {
            case .missingValue(let option): "\(option) needs a value."
            case .notANumber(let value, let option): "\(option) needs a whole number above zero, not \(value)."
            case .unknownOption(let option): "Unknown option \(option). \(MutationTestOptions.usage)"
            }
        }
    }

    static let usage = """
        Usage: mutation-test [--package <path>] [--workers <count>] [--skip <suite>]... [--slow <suite>]... \
        [--only <path part>]... [--limit <count>] [--survivors-of <report.json>] [--report-name <name>] [--list] [--help]
        """

    var packageRoot = FileManager.default.currentDirectoryPath
    var workerCount = 2
    private static let defaultSkippedSuites = ["ScanningSpeedTests"]
    private static let defaultSlowSuites = ["Properties", "RepeatedSampleTests", "MutationalFuzzTests", "RepeatedPieceGrowthTests"]

    var onlyPaths: [String] = []
    var limit: Int?
    var survivorsOf: String?
    var reportName = "report"
    var listsMutantsOnly = false
    var showsUsageOnly = false
    private var chosenSkippedSuites: [String] = []
    private var chosenSlowSuites: [String] = []

    var outputDirectory: String { packageRoot + "/.build/mutation-testing" }
    var unconfirmedFailureLogDirectory: String { outputDirectory + "/\(reportName)-unconfirmed-failures" }
    var testStages: [TestStage] {
        TestStage.stages(
            skipping: chosenSkippedSuites.isEmpty ? Self.defaultSkippedSuites : chosenSkippedSuites,
            slowSuites: chosenSlowSuites.isEmpty ? Self.defaultSlowSuites : chosenSlowSuites)
    }

    static func parse(_ arguments: [String]) throws -> Self {
        var options = Self()
        var remaining = arguments[...]
        while let option = remaining.popFirst() {
            if option == "--list" {
                options.listsMutantsOnly = true
                continue
            }
            if option == "--help" {
                options.showsUsageOnly = true
                continue
            }
            guard let value = remaining.popFirst() else { throw Problem.missingValue(option) }
            try options.set(option, to: value)
        }
        return options
    }

    private mutating func set(_ option: String, to value: String) throws {
        switch option {
        case "--package": packageRoot = URL(fileURLWithPath: value).standardizedFileURL.path
        case "--workers": workerCount = try Self.positiveNumber(value, option: option)
        case "--skip": chosenSkippedSuites.append(value)
        case "--slow": chosenSlowSuites.append(value)
        case "--only": onlyPaths.append(value)
        case "--limit": limit = try Self.positiveNumber(value, option: option)
        case "--survivors-of": survivorsOf = value
        case "--report-name": reportName = value
        default: throw Problem.unknownOption(option)
        }
    }

    private static func positiveNumber(_ value: String, option: String) throws -> Int {
        guard let number = Int(value), number > 0 else { throw Problem.notANumber(value, option: option) }
        return number
    }
}

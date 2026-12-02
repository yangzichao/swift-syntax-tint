import Foundation

enum FuzzSettings {
    private static let longestInputByDefault = 4_096
    private static let longestInputWhenTimed = 32_768
    private static let shortestSlowScanMilliseconds = 50

    static let secondsPerLanguage = ProcessInfo.processInfo.environment["SYNTAX_TINT_FUZZ_SECONDS"].flatMap { Double($0) }
    static let inputsPerLanguageByDefault = 300
    static let longestInput = secondsPerLanguage == nil ? longestInputByDefault : longestInputWhenTimed
    static let slowestScanAgainstASample = 40.0
    static let shortestSlowScan = Duration.milliseconds(shortestSlowScanMilliseconds)
}

import SyntaxTint

struct ScanTiming {
    private static let calibrationLength = 16_384
    private static let runsPerMeasurement = 2
    private static let attosecondsPerSecond = 1e18

    private let secondsPerUnit: Double

    init(calibratingWith sample: String, language: SyntaxLanguage) {
        let text = String(repeating: sample + "\n", count: max(1, Self.calibrationLength / max(sample.utf16.count, 1)))
        secondsPerUnit = Self.fastestScan(of: text, language: language) / Double(text.utf16.count)
    }

    func slowScanProblem(in text: String, language: SyntaxLanguage) -> String? {
        let allowed = max(
            Double(text.utf16.count) * secondsPerUnit * FuzzSettings.slowestScanAgainstASample,
            Self.seconds(FuzzSettings.shortestSlowScan))
        guard Self.fastestScan(of: text, language: language) > allowed else { return nil }
        let elapsed = Self.fastestScan(of: text, language: language)
        guard elapsed > allowed else { return nil }
        let times = elapsed / (Double(text.utf16.count) * secondsPerUnit)
        return "scanning \(text.utf16.count) units took \(elapsed) s, \(Int(times))× as long per unit as the sample"
    }

    private static func fastestScan(of text: String, language: SyntaxLanguage) -> Double {
        var fastest = Double.infinity
        for _ in 0..<runsPerMeasurement {
            let start = ContinuousClock.now
            _ = language.tokens(in: text)
            fastest = min(fastest, seconds(ContinuousClock.now - start))
        }
        return fastest
    }

    private static func seconds(_ duration: Duration) -> Double {
        Double(duration.components.seconds) + Double(duration.components.attoseconds) / attosecondsPerSecond
    }
}

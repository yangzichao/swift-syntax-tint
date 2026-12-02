import Foundation
import SyntaxTint
import Testing

struct ScanningSpeedTests {
    private static let swiftSample = """
        import Foundation

        @MainActor final class Loader: Sendable {
            private let cache: [String: Int] = [:] // keyed by path
            func load(_ path: String, retries: Int = 3) async throws -> Data? {
                guard let url = URL(string: "file://\\(path)") else { return nil }
                return try await fetch(url, attempts: retries * 2, timeout: 1.5e2)
            }
        }

        """

    @Test func oneMegabyteOfSwiftScansWithinTwoSeconds() {
        let text = String(repeating: Self.swiftSample, count: 1_048_576 / Self.swiftSample.utf16.count)
        let start = ContinuousClock.now
        let tokens = SyntaxLanguage.swift.tokens(in: text)
        let elapsed = ContinuousClock.now - start
        #expect(tokens.count > 50_000)
        #expect(elapsed < .seconds(2), "\(elapsed)")
    }
}

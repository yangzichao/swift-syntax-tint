import SyntaxTint
import Testing

struct NumberTests {
    @Test func numbersTakeTheirBaseFractionExponentAndSuffix() {
        #expect(
            coloredText("0xFF 1_000 2.5e-3 1E10 6e+5 10u 3.0f .5", as: .c) == [
                "number 0xFF", "number 1_000", "number 2.5e-3", "number 1E10", "number 6e+5", "number 10u", "number 3.0f", "number .5",
            ])
    }

    @Test func rangeOperatorsSplitNumbers() {
        #expect(coloredText("0..<10, 1...5", as: .swift) == ["number 0", "number 10", "number 1", "number 5"])
    }

    @Test func digitsInsideAWordAreNotANumber() {
        #expect(coloredText("x1 = utf8", as: .python).isEmpty)
    }
}

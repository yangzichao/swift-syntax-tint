import SwiftParser
import SwiftSyntax

final class MutantFinder: SyntaxVisitor {
    private static let swappedOperators = [
        "<": "<=", "<=": "<", ">": ">=", ">=": ">", "==": "!=", "!=": "==", "&&": "||", "||": "&&", "+": "-", "-": "+",
        "+=": "-=", "-=": "+=", "..<": "...", "...": "..<",
    ]
    private static let integerPrefixesLeftAlone = ["0x", "0b", "0o"]

    private let file: String
    private let converter: SourceLocationConverter
    private let emptiesStrings: Bool
    private(set) var mutants: [Mutant] = []

    static func mutants(inFile file: String, source: String, emptiesStrings: Bool) -> [Mutant] {
        let tree = Parser.parse(source: source)
        let finder = MutantFinder(
            file: file, converter: SourceLocationConverter(fileName: file, tree: tree), emptiesStrings: emptiesStrings)
        finder.walk(tree)
        return finder.mutants.sorted { $0.byteRange.lowerBound < $1.byteRange.lowerBound }
    }

    private init(file: String, converter: SourceLocationConverter, emptiesStrings: Bool) {
        self.file = file
        self.converter = converter
        self.emptiesStrings = emptiesStrings
        super.init(viewMode: .sourceAccurate)
    }

    override func visit(_ token: TokenSyntax) -> SyntaxVisitorContinueKind {
        switch token.tokenKind {
        case .binaryOperator(let text):
            if let replacement = Self.swappedOperators[text] { add(token, replacement: replacement, operation: .swappedOperator) }
        case .keyword(.true):
            add(token, replacement: "false", operation: .flippedBoolean)
        case .keyword(.false):
            add(token, replacement: "true", operation: .flippedBoolean)
        case .integerLiteral(let text):
            if let replacement = Self.changedInteger(text) { add(token, replacement: replacement, operation: .changedInteger) }
        default:
            break
        }
        return .visitChildren
    }

    override func visit(_ node: PrefixOperatorExprSyntax) -> SyntaxVisitorContinueKind {
        if node.operator.text == "!" { add(node, replacement: node.expression.trimmedDescription, operation: .removedNegation) }
        return .visitChildren
    }

    override func visit(_ node: StringLiteralExprSyntax) -> SyntaxVisitorContinueKind {
        guard emptiesStrings, node.segments.count == 1, case .stringSegment(let segment) = node.segments.first,
            !segment.content.text.isEmpty
        else { return .visitChildren }
        add(node, replacement: "\"\"", operation: .emptiedString)
        return .skipChildren
    }

    override func visit(_ node: CodeBlockItemListSyntax) -> SyntaxVisitorContinueKind {
        guard node.count > 1 else { return .visitChildren }
        for statement in node where Self.isRemovable(statement.item) {
            add(statement, replacement: "", operation: .removedStatement)
        }
        return .visitChildren
    }

    private static func isRemovable(_ item: CodeBlockItemSyntax.Item) -> Bool {
        switch item {
        case .expr(let expression):
            if expression.is(FunctionCallExprSyntax.self) { return true }
            guard let sequence = expression.as(SequenceExprSyntax.self) else { return false }
            return sequence.elements.contains { element in
                element.is(AssignmentExprSyntax.self)
                    || element.as(BinaryOperatorExprSyntax.self).map { ["+=", "-="].contains($0.operator.text) } == true
            }
        case .stmt(let statement):
            return statement.is(ContinueStmtSyntax.self)
        case .decl:
            return false
        }
    }

    private static func changedInteger(_ text: String) -> String? {
        guard !integerPrefixesLeftAlone.contains(where: text.hasPrefix), let value = Int(text.filter { $0 != "_" }) else {
            return nil
        }
        return value == 1 ? "0" : String(value + 1)
    }

    private func add(_ node: some SyntaxProtocol, replacement: String, operation: Mutant.Operation) {
        let start = node.positionAfterSkippingLeadingTrivia
        let location = converter.location(for: start)
        mutants.append(
            Mutant(
                file: file, line: location.line, column: location.column,
                byteRange: start.utf8Offset..<node.endPositionBeforeTrailingTrivia.utf8Offset, original: node.trimmedDescription,
                replacement: replacement, operation: operation))
    }
}

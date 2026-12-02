struct ShebangLine {
    let interpreterName: String

    init?(_ line: String) {
        guard line.hasPrefix("#!") else { return nil }
        let words = line.dropFirst(2).split(whereSeparator: \.isWhitespace)
        guard let command = words.first?.split(separator: "/").last else { return nil }
        let interpreter =
            command == "env"
            ? words.dropFirst().first { !$0.hasPrefix("-") && !$0.contains("=") }
            : command
        guard let interpreter else { return nil }
        interpreterName = String(interpreter.reversed().drop { $0.isNumber || $0 == "." }.reversed()).lowercased()
    }
}

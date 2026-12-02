import Foundation

enum Progress {
    static func say(_ line: String) {
        FileHandle.standardError.write(Data((line + "\n").utf8))
    }

    static func stop(because error: any Error) -> Never {
        say("\(error)")
        exit(EXIT_FAILURE)
    }
}

extension Duration {
    var formattedSeconds: String {
        formatted(.units(allowed: [.seconds], width: .narrow, fractionalPart: .show(length: 1)))
    }
}

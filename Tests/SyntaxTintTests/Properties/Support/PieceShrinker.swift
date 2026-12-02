struct PieceShrinker {
    private static let chunkDivisor = 2

    let shrinksWithinPieces: Bool

    func shrink(_ pieces: [String], stillFails: ([String]) -> Bool) -> [String] {
        var smallest = removingChunks(from: pieces, stillFails: stillFails)
        if shrinksWithinPieces { smallest = removingCharacters(from: smallest, stillFails: stillFails) }
        return smallest
    }

    private func removingChunks(from pieces: [String], stillFails: ([String]) -> Bool) -> [String] {
        var smallest = pieces
        var chunkSize = max(smallest.count / Self.chunkDivisor, 1)
        while true {
            var start = 0
            var removedAny = false
            while start < smallest.count {
                var candidate = smallest
                candidate.removeSubrange(start..<min(start + chunkSize, smallest.count))
                if stillFails(candidate) {
                    smallest = candidate
                    removedAny = true
                } else {
                    start += chunkSize
                }
            }
            if !removedAny {
                guard chunkSize > 1 else { return smallest }
                chunkSize /= Self.chunkDivisor
            }
        }
    }

    private func removingCharacters(from pieces: [String], stillFails: ([String]) -> Bool) -> [String] {
        var smallest = pieces
        for pieceIndex in smallest.indices {
            var characterOffset = 0
            while characterOffset < smallest[pieceIndex].count {
                var candidate = smallest
                var piece = Array(candidate[pieceIndex])
                piece.remove(at: characterOffset)
                candidate[pieceIndex] = String(piece)
                if stillFails(candidate) {
                    smallest = candidate
                } else {
                    characterOffset += 1
                }
            }
        }
        return smallest.filter { !$0.isEmpty }
    }
}

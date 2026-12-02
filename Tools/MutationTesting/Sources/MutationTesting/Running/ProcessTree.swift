import Darwin

/// `swift test` starts its test helper in a process group of its own, so ending the group `swift test` runs in leaves a
/// helper stuck in a loop running after a timeout.
enum ProcessTree {
    private static let mostChildrenListed = 1_024

    static func end(_ root: pid_t) {
        for member in [root] + descendants(of: root) {
            kill(-member, SIGKILL)
            kill(member, SIGKILL)
        }
    }

    private static func descendants(of root: pid_t) -> [pid_t] {
        var found: [pid_t] = []
        var parents = [root]
        while let parent = parents.popLast() {
            var children = [pid_t](repeating: 0, count: mostChildrenListed)
            let childCount = children.withUnsafeMutableBytes { buffer in
                unsafe proc_listchildpids(parent, buffer.baseAddress, Int32(buffer.count))
            }
            let listed = children.prefix(Int(max(childCount, 0)))
            found += listed
            parents += listed
        }
        return found
    }
}

import Darwin
import Foundation

struct ChildProcess {
    struct Result: Sendable {
        let succeeded: Bool
        let timedOut: Bool
        let duration: Duration
    }

    enum Failure: Error, CustomStringConvertible {
        case couldNotStart(String, errorNumber: Int32)

        var description: String {
            switch self {
            case .couldNotStart(let command, let errorNumber):
                "Could not start \(command): \(POSIXError(POSIXErrorCode(rawValue: errorNumber) ?? .EPERM).localizedDescription)"
            }
        }
    }

    private static let pollInterval: useconds_t = 50_000

    let arguments: [String]
    let directory: String
    let logPath: String

    func run(timeout: Duration) throws -> Result {
        var fileActions: posix_spawn_file_actions_t?
        unsafe posix_spawn_file_actions_init(&fileActions)
        defer { unsafe posix_spawn_file_actions_destroy(&fileActions) }
        unsafe posix_spawn_file_actions_addchdir_np(&fileActions, directory)
        unsafe posix_spawn_file_actions_addopen(&fileActions, STDIN_FILENO, "/dev/null", O_RDONLY, 0)
        unsafe posix_spawn_file_actions_addopen(&fileActions, STDOUT_FILENO, logPath, O_WRONLY | O_CREAT | O_TRUNC, 0o644)
        unsafe posix_spawn_file_actions_adddup2(&fileActions, STDOUT_FILENO, STDERR_FILENO)

        var attributes: posix_spawnattr_t?
        unsafe posix_spawnattr_init(&attributes)
        defer { unsafe posix_spawnattr_destroy(&attributes) }
        unsafe posix_spawnattr_setflags(&attributes, Int16(POSIX_SPAWN_SETPGROUP))
        unsafe posix_spawnattr_setpgroup(&attributes, 0)

        let environment = ProcessInfo.processInfo.environment.map { "\($0.key)=\($0.value)" }
        let argumentPointers = unsafe arguments.map { unsafe strdup($0) } + [nil]
        defer { for unsafe pointer in unsafe argumentPointers { unsafe free(pointer) } }
        let environmentPointers = unsafe environment.map { unsafe strdup($0) } + [nil]
        defer { for unsafe pointer in unsafe environmentPointers { unsafe free(pointer) } }
        var processIdentifier = pid_t()
        let start = ContinuousClock.now
        let spawnError = unsafe posix_spawnp(
            &processIdentifier, arguments[0], &fileActions, &attributes, argumentPointers, environmentPointers)
        guard spawnError == 0 else { throw Failure.couldNotStart(arguments.joined(separator: " "), errorNumber: spawnError) }
        return waitForExit(of: processIdentifier, startedAt: start, timeout: timeout)
    }

    private func waitForExit(of processIdentifier: pid_t, startedAt start: ContinuousClock.Instant, timeout: Duration) -> Result {
        var waitStatus = Int32()
        while unsafe waitpid(processIdentifier, &waitStatus, WNOHANG) == 0 {
            if ContinuousClock.now - start > timeout {
                ProcessTree.end(processIdentifier)
                unsafe waitpid(processIdentifier, &waitStatus, 0)
                return Result(succeeded: false, timedOut: true, duration: ContinuousClock.now - start)
            }
            usleep(Self.pollInterval)
        }
        kill(-processIdentifier, SIGKILL)
        return Result(succeeded: waitStatus == 0, timedOut: false, duration: ContinuousClock.now - start)
    }
}

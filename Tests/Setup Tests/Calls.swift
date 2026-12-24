import File_System_Test_Support
import Process
import Process_Interface
import Setup
import Synchronization

final class Calls: Sendable {
    // SAFETY: a process may be run from any thread, and the contract that runs it is synchronous.
    private let made = Mutex<[[String]]>([])

    var all: [[String]] { made.withLock { $0 } }

    func machine(home: File.Directory, answer: @escaping @Sendable ([String]) -> String? = { _ in "" }) -> Setup.Machine {
        let running = Process.Running { input in
            let arguments = Array(input.configuration.arguments.dropFirst())
            self.made.withLock { $0.append(arguments) }
            guard let text = answer(arguments) else { return Process.Output(status: .exited(code: 1)) }
            return Process.Output(status: .exited(code: 0), stdout: Array(text.utf8))
        }
        return Setup.Machine(
            home: home,
            backup: File.Directory(File.Path(stringLiteral: "\(home.path)/backup")),
            program: Process.Program(running: running, path: ["/usr/bin", "/bin"])
        )
    }
}

func scratch(_ body: (File.Directory) async throws -> Void) async throws {
    try await File.Directory.temporary { directory in try await body(directory) }
}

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
            let arguments = Self.words(of: input.configuration)
            self.made.withLock { $0.append(arguments) }
            guard let text = answer(arguments) else { return Process.Output(status: .exited(code: 1)) }
            return Process.Output(status: .exited(code: 0), stdout: Array(text.utf8))
        }
        return Setup.Machine(
            home: home,
            backup: File.Directory(File.Path(stringLiteral: "\(home.path)/backup")),
            program: Process.Program(running: running, path: ["\(home.path)/tools", "/usr/bin", "/bin"])
        )
    }

    private static func words(of configuration: Process.Spawn.Configuration) -> [String] {
        #if os(Windows)
            var words = [configuration.executable] + configuration.arguments
            for name in standIns where words[0].lowercased().hasSuffix("\\\(name).exe") { words[0] = name }
            return words
        #else
            return Array(configuration.arguments.dropFirst())
        #endif
    }
}

#if os(Windows)
    private let standIns = ["git", "login", "logout", "swift"]
#endif

func scratch(_ body: (File.Directory) async throws -> Void) async throws {
    try await File.Directory.temporary { directory in
        #if os(Windows)
            for name in standIns {
                try Calls().machine(home: directory).write("", to: whole("\(directory.path)/tools/\(name).exe"))
            }
        #endif
        try await body(directory)
    }
}

func whole(_ text: String) -> File.Path {
    #if os(Windows)
        return File.Path(stringLiteral: text).normalized
    #else
        return File.Path(stringLiteral: text)
    #endif
}

func below(_ folder: File.Directory, _ path: File.Path) -> File.Path {
    #if os(Windows)
        return whole("\(folder.path)/\(path.string.filter { $0 != ":" })")
    #else
        return whole("\(folder.path)\(path)")
    #endif
}

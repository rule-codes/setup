import File_System_Test_Support
import Process
import Process_Interface
import Setup
import Testing

@Suite struct `Setup.Machine Tests` {
    @Test func `a conversation that fails throws how the program ended`() async throws {
        try await scratch { home in
            let calls = Calls()
            let machine = calls.machine(home: home) { $0 == ["login"] ? "" : nil }
            try machine.converse(["login"])
            #expect(throws: Setup.Failure.self) { try machine.converse(["logout"]) }
            #expect(calls.all == [["login"], ["logout"]])
        }
    }

    @Test func `a path is below the home folder, and what is kept stands below the backup folder by its whole path`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            #expect(machine.path("a/b").string == whole("\(home.path)/a/b").string)
            #expect(machine.path("/a").string == whole("\(home.path)/a").string)
            try machine.write("mine", to: machine.path("a/b"))
            try machine.keep(machine.path("a/b"))
            #expect(machine.text(at: machine.path("a/b")) == nil)
            #expect(machine.text(at: below(machine.backup, "\(home.path)/a/b")) == "mine")
        }
    }

    @Test func `a program that fails is told by the end of what it said, or by how it ended`() async throws {
        try await scratch { home in
            let running = Process.Running { input in
                Process.Output(status: .exited(code: 3), stderr: input.configuration.arguments.contains("loud") ? Array("one\ntwo\n".utf8) : [])
            }
            let machine = Setup.Machine(home: home, backup: home, program: Process.Program(running: running, path: ["/bin"]))
            #expect(throws: Setup.Failure("one\ntwo")) { try machine.perform(["/bin/say", "loud"]) }
            #expect(throws: Setup.Failure("exit status 3")) { try machine.perform(["/bin/say", "quiet"]) }
        }
    }

    @Test func `below a file nothing is written, made or kept`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            try machine.write("", to: machine.path("file"))
            #expect(throws: Setup.Failure.self) { try machine.write("", to: machine.path("file/a")) }
            #expect(throws: Setup.Failure.self) { try machine.make(parentOf: machine.path("file/a/b")) }
            try machine.write("", to: below(machine.backup, "\(home.path)/file/kept"))
            #expect(throws: Setup.Failure.self) { try machine.keep(machine.path("file")) }
            #expect(machine.text(at: machine.path("file"))?.isEmpty == true)
            #expect(machine.entries(of: machine.path("file")).isEmpty)
        }
    }

    @Test func `a path without a folder needs none made`() async throws {
        try await scratch { home in
            #expect(throws: Never.self) { try Calls().machine(home: home).make(parentOf: "/") }
        }
    }

    @Test func `the entries of a folder come in the order of their paths`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            for name in ["b", "c", "a"] { try machine.write(name, to: machine.path("folder/\(name)")) }
            #expect(machine.entries(of: machine.path("folder")) == ["a", "b", "c"].map { machine.path("folder/\($0)") })
        }
    }
}

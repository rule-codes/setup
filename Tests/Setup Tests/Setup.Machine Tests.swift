import File_System_Test_Support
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

    @Test func `the entries of a folder come in the order of their paths`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            for name in ["b", "c", "a"] { try machine.write(name, to: machine.path("folder/\(name)")) }
            #expect(machine.entries(of: machine.path("folder")) == ["a", "b", "c"].map { machine.path("folder/\($0)") })
        }
    }
}

import File_System_Test_Support
import Setup
import Testing

@Suite struct `Setup.Include Tests` {
    @Test func `a link in the place of an include is replaced, though its target says the same`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            let include = Setup.Include(machine.path(".zprofile"), lines: ["source a"])
            try machine.write("source a\n", to: machine.path("target"))
            _ = await Setup.Report.apply([Setup.Step("link") { Setup.Link(include.path, to: machine.path("target")).differences(on: machine) }]) { _ in }
            #expect(await Setup.Report.apply([Setup.Step("include") { include.differences(on: machine) }]) { _ in }.repaired == 1)
            #expect(Setup.Link.target(of: include.path) == nil)
            #expect(Setup.Link.target(of: "\(machine.backup.path)\(include.path)") == machine.path("target"))
            #expect(machine.text(at: include.path) == "source a\n")
        }
    }

    @Test func `what an app adds below an include is reported and kept`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            let include = Setup.Include(machine.path(".gitconfig"), lines: ["[include]", "\tpath = /dotfiles/gitconfig"])
            #expect(await Setup.Report.apply([Setup.Step("include") { include.differences(on: machine) }]) { _ in }.repaired == 1)
            #expect(include.differences(on: machine).isEmpty)
            let grown = "[include]\n\tpath = /dotfiles/gitconfig\n\n[filter \"lfs\"]\n"
            try machine.write(grown, to: include.path)
            var said: [String] = []
            #expect(await Setup.Report.apply([Setup.Step("include") { include.differences(on: machine) }]) { said.append($0) }.left == 1)
            #expect(said.first?.hasSuffix("\n    [filter \"lfs\"]") == true)
            #expect(machine.text(at: include.path) == grown)
        }
    }
}

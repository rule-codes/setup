import File_System_Test_Support
import Setup
import Testing

@Suite struct `Setup.Include Tests` {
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

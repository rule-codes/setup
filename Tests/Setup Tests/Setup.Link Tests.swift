import File_System_Test_Support
import Setup
import Testing

@Suite struct `Setup.Link Tests` {
    @Test func `a link is made once, and what stood there is kept`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            try machine.write("mine", to: machine.path("zshrc"))
            try machine.write("theirs", to: machine.path(".zshrc"))
            let step = Setup.Step("link") { Setup.Link(machine.path(".zshrc"), to: machine.path("zshrc")).differences(on: machine) }
            var said: [String] = []
            #expect(Setup.Report.plan([step]) { said.append($0) }.left == 1)
            #expect(said == ["would: link \(machine.path(".zshrc")) -> \(machine.path("zshrc"))"])
            #expect(machine.text(at: machine.path(".zshrc")) == "theirs")
            #expect(await Setup.Report.apply([step]) { _ in }.repaired == 1)
            #expect(machine.text(at: machine.path(".zshrc")) == "mine")
            #expect(machine.text(at: "\(machine.backup.path)\(machine.path(".zshrc"))") == "theirs")
            #expect(step.differences().isEmpty)
        }
    }

    @Test func `a link whose target is gone goes to the backup folder`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            _ = await Setup.Report.apply([Setup.Step("link") { Setup.Link(machine.path("skills/old"), to: machine.path("gone")).differences(on: machine) }]) { _ in }
            let step = Setup.Step("dangling") { Setup.Link.dangling(in: machine.path("skills"), on: machine) }
            #expect(await Setup.Report.apply([step]) { _ in }.repaired == 1)
            #expect(machine.entries(of: machine.path("skills")).isEmpty)
        }
    }
}

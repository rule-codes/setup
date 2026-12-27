import File_System
import File_System_Test_Support
import Setup
import Testing

@Suite struct `Setup.Clone Tests` {
    @Test func `a repository is cloned where none stands`() async throws {
        try await scratch { home in
            let calls = Calls()
            let machine = calls.machine(home: home)
            let clone = Setup.Clone("https://example.invalid/a.git", at: machine.path("a"))
            #expect(await Setup.Report.apply([Setup.Step("clone") { clone.differences(on: machine) }]) { _ in }.repaired == 1)
            #expect(calls.all == [["git", "clone", "--quiet", "--depth", "1", "https://example.invalid/a.git", "\(machine.path("a"))"]])
            try machine.write("ref", to: machine.path("a/.git"))
            #expect(clone.differences(on: machine).isEmpty)
        }
    }
}

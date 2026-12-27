import File_System_Test_Support
import Plist
import Setup
import Testing

@Suite struct `Setup.Agent Tests` {
    @Test func `an agent is written once, and started when it does not run`() async throws {
        try await scratch { home in
            let calls = Calls()
            let machine = calls.machine(home: home) { $0 == ["/usr/bin/id", "-u"] ? "501\n" : "" }
            var agent = Setup.Agent("nl.example", runs: ["/bin/true"], start: .daily(hour: 2, minute: 0), kind: "Background", log: "/tmp/log")
            agent.environment = [(name: "PATH", value: "/bin")]
            let made = agent
            #expect(await Setup.Report.apply([Setup.Step("agent") { made.differences(on: machine) }]) { _ in }.repaired == 1)
            #expect(calls.all.last == ["/bin/launchctl", "bootstrap", "gui/501", "\(machine.path("Library/LaunchAgents/nl.example.plist"))"])
            #expect(made.differences(on: machine).isEmpty)
            let path = machine.path("Library/LaunchAgents/nl.example.plist")
            let list = try Plist.parse(Array((machine.text(at: path) ?? "").utf8))
            let turned = Plist.dictionary((list.dictionary ?? []).reversed().map { ($0.key, $0.value) })
            try machine.write(try turned.serialize.xml(), to: path)
            #expect(made.differences(on: machine).isEmpty)
            let stopped = calls.machine(home: home) { $0.contains("print") ? nil : "501" }
            #expect(await Setup.Report.apply([Setup.Step("agent") { made.differences(on: stopped) }]) { _ in }.repaired == 1)
            #expect(calls.all.last == ["/bin/launchctl", "bootstrap", "gui/501", "\(path)"])
            var gentle = made
            gentle.isGentle = true
            #expect(made != gentle)
        }
    }
}

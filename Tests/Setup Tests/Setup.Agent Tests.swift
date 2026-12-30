import File_System
import File_System_Test_Support
import Plist
import Setup
import Testing

@Suite struct `Setup.Agent Tests` {
    @Test(arguments: ["a\u{0}b", "a\nb", "a/b"]) func `an agent whose label cannot name a file is left for a person`(label: String) async throws {
        try await scratch { home in
            let calls = Calls()
            let agent = Setup.Agent(label, runs: ["/bin/true"], start: .always, kind: "Background", log: "/tmp/log")
            let differences = agent.differences(on: calls.machine(home: home))
            #expect(differences.map(\.text) == ["start an agent \(label): the label cannot name a file"])
            #expect(Setup.Report.plan([Setup.Step("agent") { differences }]) { _ in }.left == 1)
            #expect(calls.all.isEmpty)
        }
    }

    @Test func `an agent states all it was given, in the keys of launchd`() {
        let directory: File.Path = "/work"
        let log: File.Path = "/log"
        var agent = Setup.Agent("a", runs: ["/bin/b", "c"], start: .always, kind: "Standard", log: log)
        agent.directory = directory
        agent.isGentle = true
        #expect(
            agent.list
                == .dictionary([
                    ("Label", "a"), ("ProgramArguments", ["/bin/b", "c"]), ("WorkingDirectory", .string("\(directory)")), ("RunAtLoad", true), ("KeepAlive", true),
                    ("ProcessType", "Standard"), ("LowPriorityIO", true), ("StandardOutPath", .string("\(log)")), ("StandardErrorPath", .string("\(log)")),
                ])
        )
        agent = Setup.Agent("a", runs: [], start: .daily(hour: 4, minute: 30), kind: "Background", log: log)
        agent.environment = [(name: "PATH", value: "/bin")]
        #expect(
            agent.list
                == .dictionary([
                    ("Label", "a"), ("ProgramArguments", []), ("EnvironmentVariables", .dictionary([("PATH", "/bin")])),
                    ("StartCalendarInterval", .dictionary([("Hour", 4), ("Minute", 30)])), ("ProcessType", "Background"),
                    ("StandardOutPath", .string("\(log)")), ("StandardErrorPath", .string("\(log)")),
                ])
        )
    }

    @Test func `a file that holds no agent is written anew`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            try machine.write("no list", to: machine.path("Library/LaunchAgents/a.plist"))
            let agent = Setup.Agent("a", runs: ["/bin/b"], start: .always, kind: "Standard", log: "/log")
            #expect(await Setup.Report.apply([Setup.Step("agent") { agent.differences(on: machine) }]) { _ in }.repaired == 1)
            #expect(agent.differences(on: machine).isEmpty)
        }
    }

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

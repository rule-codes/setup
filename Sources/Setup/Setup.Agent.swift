public import File_System
public import Plist

extension Setup {
    public struct Agent: Equatable, Sendable {
        public let label: Swift.String

        public let arguments: [Swift.String]

        public let start: Start

        public let kind: Swift.String

        public let log: File.Path

        public var environment: [(name: Swift.String, value: Swift.String)] = []

        public var directory: File.Path?

        public var isGentle = false

        public init(_ label: Swift.String, runs arguments: [Swift.String], start: Start, kind: Swift.String, log: File.Path) {
            self.label = label
            self.arguments = arguments
            self.start = start
            self.kind = kind
            self.log = log
        }
    }
}

extension Setup.Agent {
    public static func == (left: Self, right: Self) -> Swift.Bool { left.list == right.list }

    public var list: Plist {
        var members: [(Swift.String, Plist)] = [("Label", .string(label)), ("ProgramArguments", .array(arguments.map(Plist.string)))]
        if let directory { members.append(("WorkingDirectory", .string("\(directory)"))) }
        if !environment.isEmpty { members.append(("EnvironmentVariables", .dictionary(environment.map { ($0.name, .string($0.value)) }))) }
        switch start {
        case .daily(let hour, let minute):
            members.append(("StartCalendarInterval", .dictionary([("Hour", .integer(hour)), ("Minute", .integer(minute))])))

        case .always:
            members += [("RunAtLoad", true), ("KeepAlive", true)]
        }
        members.append(("ProcessType", .string(kind)))
        if isGentle { members.append(("LowPriorityIO", true)) }
        members += [("StandardOutPath", .string("\(log)")), ("StandardErrorPath", .string("\(log)"))]
        return .dictionary(members)
    }

    public func differences(on machine: Setup.Machine) -> [Setup.Difference] {
        guard let file = Self.file(of: label) else {
            return [Setup.Difference("start an agent \(label): the label cannot name a file", .hand)]
        }
        let path = machine.path("Library/LaunchAgents") / file
        let domain = "gui/\(machine.program.run(["/usr/bin/id", "-u"]).output.prefix(while: \.isNumber))"
        guard Self.list(at: path, on: machine).map(Self.ordered) == Self.ordered(list) else {
            return [
                Setup.Difference(
                    "write \(path) and start it (runs \(arguments.joined(separator: " ")))",
                    .repair { () throws(Setup.Failure) in
                        try machine.write(try xml(), to: path)
                        _ = machine.program.run(["/bin/launchctl", "bootout", "\(domain)/\(label)"])
                        try machine.perform(["/bin/launchctl", "bootstrap", domain, "\(path)"])
                    }
                )
            ]
        }
        guard !machine.program.run(["/bin/launchctl", "print", "\(domain)/\(label)"]).succeeded else { return [] }
        return [
            Setup.Difference(
                "launchctl bootstrap \(domain) \(path)",
                .repair { () throws(Setup.Failure) in try machine.perform(["/bin/launchctl", "bootstrap", domain, "\(path)"]) }
            )
        ]
    }

    private static func file(of label: Swift.String) -> File.Path.Component? {
        do throws(File.Path.Component.Error) {
            return try File.Path.Component("\(label).plist")
        } catch {
            return nil
        }
    }

    private static func list(at path: File.Path, on machine: Setup.Machine) -> Plist? {
        guard let text = machine.text(at: path) else { return nil }
        do throws(Plist.Error) {
            return try Plist.parse(Swift.Array(text.utf8))
        } catch {
            return nil
        }
    }

    private static func ordered(_ list: Plist) -> Plist {
        guard let members = list.dictionary else { return list }
        return .dictionary(members.sorted { $0.key < $1.key }.map { ($0.key, ordered($0.value)) })
    }

    private func xml() throws(Setup.Failure) -> Swift.String {
        do throws(Plist.Error) {
            return try list.serialize.xml()
        } catch {
            throw Setup.Failure("\(error)")
        }
    }
}

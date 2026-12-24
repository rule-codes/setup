#if os(macOS)
    extension Setup {
        public struct Preference: Equatable, Sendable {
            public let suite: Swift.String

            public let key: Swift.String

            public let value: Value

            public let scope: Scope

            public init(_ suite: Swift.String, _ key: Swift.String, _ value: Value, scope: Scope = .user) {
                self.suite = suite
                self.key = key
                self.value = value
                self.scope = scope
            }
        }
    }

    extension Setup.Preference {
        public var name: Swift.String { (scope == .host ? "-currentHost " : "") + "\(suite) \(key)" }

        private var tool: [Swift.String] { ["/usr/bin/defaults"] + (scope == .host ? ["-currentHost"] : []) }

        public func found(on machine: Setup.Machine) -> Swift.String? {
            let output = machine.program.run(tool + ["read", suite, key])
            guard output.succeeded else { return nil }
            return output.output.hasSuffix("\n") ? Swift.String(output.output.dropLast()) : output.output
        }

        public func differences(on machine: Setup.Machine) -> [Setup.Difference] {
            let found = found(on: machine)
            if let found, value.isShown(as: found, home: "\(machine.home.path)") { return [] }
            let (type, text) = value.written(home: "\(machine.home.path)")
            return [
                Setup.Difference(
                    "set \(name) to \(text) (is \(found ?? "unset"))",
                    .repair { () throws(Setup.Failure) in try machine.perform(tool + ["write", suite, key, "-\(type)", text]) }
                )
            ]
        }
    }
#endif

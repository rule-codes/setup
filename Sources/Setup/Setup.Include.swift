public import File_System

extension Setup {
    public struct Include: Equatable, Sendable {
        public let path: File.Path

        public let lines: [Swift.String]

        public init(_ path: File.Path, lines: [Swift.String]) {
            self.path = path
            self.lines = lines
        }
    }
}

extension Setup.Include {
    public func differences(on machine: Setup.Machine) -> [Setup.Difference] {
        let found = File.System.Stat.isSymlink(at: path) ? nil : machine.text(at: path)
        let present = found?.split(separator: "\n", omittingEmptySubsequences: false).map(Swift.String.init) ?? []
        guard present.starts(with: lines) else {
            return [
                Setup.Difference(
                    "write \(path) as only: \(lines.joined(separator: " "))",
                    .repair { () throws(Setup.Failure) in
                        try machine.keep(path)
                        try machine.write(lines.joined(separator: "\n") + "\n", to: path)
                    }
                )
            ]
        }
        let extra = present.dropFirst(lines.count).filter { !$0.allSatisfy(\.isWhitespace) }
        guard !extra.isEmpty else { return [] }
        return [
            Setup.Difference(
                "\(path) holds more than its include (an app wrote it): keep what is wanted elsewhere, then delete it from \(path):\n"
                    + extra.map { "    \($0)" }.joined(separator: "\n"),
                .hand
            )
        ]
    }
}

extension Setup.Include: Swift.Hashable {}

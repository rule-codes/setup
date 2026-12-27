public import File_System

extension Setup {
    public struct Clone: Equatable, Sendable {
        public let address: Swift.String

        public let path: File.Path

        public init(_ address: Swift.String, at path: File.Path) {
            self.address = address
            self.path = path
        }
    }
}

extension Setup.Clone {
    public func differences(on machine: Setup.Machine) -> [Setup.Difference] {
        guard !File.System.Stat.exists(at: File.Path(stringLiteral: "\(path)/.git")) else { return [] }
        return [
            Setup.Difference(
                "git clone \(address) \(path)",
                .repair { () throws(Setup.Failure) in
                    try machine.perform(["git", "clone", "--quiet", "--depth", "1", address, "\(path)"])
                }
            )
        ]
    }
}

extension Setup.Clone: Swift.Hashable {}

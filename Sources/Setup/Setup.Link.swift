public import File_System

extension Setup {
    public struct Link: Equatable, Sendable {
        public let path: File.Path

        public let target: File.Path

        public init(_ path: File.Path, to target: File.Path) {
            self.path = path
            self.target = target
        }
    }
}

extension Setup.Link {
    public static func target(of path: File.Path) -> File.Path? {
        do throws(File.System.Link.Read.Target.Error) {
            return try File.System.Link.Read.Target.target(of: path)
        } catch {
            return nil
        }
    }

    public func differences(on machine: Setup.Machine) -> [Setup.Difference] {
        guard Self.target(of: path) != target else { return [] }
        return [
            Setup.Difference(
                "link \(path) -> \(target)",
                .repair { () throws(Setup.Failure) in
                    try machine.keep(path)
                    try machine.make(parentOf: path)
                    do throws(File.System.Link.Symbolic.Error) {
                        try File.System.Link.Symbolic.create(at: path, pointingTo: target)
                    } catch {
                        throw Setup.Failure("\(error)")
                    }
                }
            )
        ]
    }

    public static func dangling(in folder: File.Path, on machine: Setup.Machine) -> [Setup.Difference] {
        machine.entries(of: folder).compactMap { path in
            guard let target = target(of: path), !File.System.Stat.exists(at: path) else { return nil }
            return Setup.Difference(
                "move dangling link \(path) (its target \(target) is gone) to the backup folder",
                .repair { () throws(Setup.Failure) in try machine.keep(path) }
            )
        }
    }
}

extension Setup.Link: Swift.Hashable {}

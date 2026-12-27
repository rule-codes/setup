public import File_System

extension Setup {
    public struct Product: Equatable, Sendable {
        public let name: Swift.String

        public let package: File.Path

        public let path: File.Path

        public var isKept = false

        public init(_ name: Swift.String, of package: File.Path, at path: File.Path) {
            self.name = name
            self.package = package
            self.path = path
        }
    }
}

extension Setup.Product {
    private var manifest: File.Path { package / "Package.swift" }

    public var age: Age {
        guard let built = Self.written(path) else { return .missing }
        let sources = File.Directory(package / "Sources")
        var isOlder = Self.written(manifest).map { $0 > built } == true
        do throws(File.Directory.Walk.Error) {
            try sources.walk.files { file in
                isOlder = isOlder || Self.written(file.path).map { $0 > built } == true
                return isOlder ? .break : .continue
            }
        } catch {
            return .older
        }
        return isOlder ? .older : .current
    }

    private static func written(_ path: File.Path) -> Time.Instant? {
        do throws(Kernel.File.Stats.Error) {
            return try File.System.Stat.info(at: path).times.modification
        } catch {
            return nil
        }
    }

    public func differences(on machine: Setup.Machine) -> [Setup.Difference] {
        guard File.System.Stat.exists(at: manifest) else { return [] }
        let reason: Swift.String
        switch age {
        case .current: return []
        case .missing: reason = "is missing"
        case .older: reason = "is older than its sources"
        }
        guard machine.has("swift") else { return [Setup.Difference("\(path) \(reason) and swift is not installed", .hand)] }
        return [
            Setup.Difference(
                "build and install \(path) (\(reason))",
                .repair { () throws(Setup.Failure) in try install(on: machine) }
            )
        ]
    }

    private func install(on machine: Setup.Machine) throws(Setup.Failure) {
        let build = ["swift", "build", "-c", "release", "--package-path", "\(package)"]
        try machine.perform(machine.builder + build + ["--product", name])
        let folder = machine.program.run(build + ["--show-bin-path"]).output.split(separator: "\n").last
        guard let folder else { throw Setup.Failure("swift build names no folder for \(name)") }
        try machine.make(parentOf: path)
        try machine.perform(["/usr/bin/install", "-m", "0755", "\(folder)/\(name)", "\(path).new"])
        if isKept, File.System.Stat.exists(at: path) {
            try machine.perform(["/bin/cp", "-p", "\(path)", "\(path).previous"])
        }
        try machine.perform(["/bin/mv", "-f", "\(path).new", "\(path)"])
    }
}

extension Setup.Product: Swift.Hashable {}

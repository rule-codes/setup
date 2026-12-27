import File_System_Test_Support
import Setup
import Testing

@Suite struct `Setup.Product Tests` {
    @Test func `a product is built when it is missing or older than its sources`() async throws {
        try await scratch { home in
            let calls = Calls()
            let machine = calls.machine(home: home) { $0.contains("--show-bin-path") ? "/built\n" : "" }
            let product = Setup.Product("tool", of: machine.path("package"), at: machine.path("bin/tool"))
            #expect(product.differences(on: machine).isEmpty)
            try machine.write("", to: machine.path("package/Package.swift"))
            try machine.write("", to: machine.path("package/Sources/tool/main.swift"))
            #expect(product.age == .missing)
            #expect(await Setup.Report.apply([Setup.Step("tool") { product.differences(on: machine) }]) { _ in }.repaired == 1)
            #expect(
                calls.all.suffix(4) == [
                    ["swift", "build", "-c", "release", "--package-path", "\(product.package)", "--product", "tool"],
                    ["swift", "build", "-c", "release", "--package-path", "\(product.package)", "--show-bin-path"], ["/usr/bin/install", "-m", "0755", "/built/tool", "\(product.path).new"],
                    ["/bin/mv", "-f", "\(product.path).new", "\(product.path)"],
                ]
            )
            #expect(File.System.Stat.isDirectory(at: machine.path("bin")))
            try machine.write("", to: product.path)
            #expect(product.age == .current)
            #expect(product.differences(on: machine).isEmpty)
            for _ in 0..<10_000 where product.age == .current {
                try machine.write("changed", to: machine.path("package/Sources/tool/main.swift"))
            }
            #expect(product.age == .older)
        }
    }

    @Test func `a product is older when any one of its sources is newer`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home)
            let product = Setup.Product("tool", of: machine.path("package"), at: machine.path("bin/tool"))
            let sources = ["a", "b"].map { machine.path("package/Sources/\($0).swift") }
            func write(_ path: File.Path, at second: Int64) throws {
                try machine.write("", to: path)
                let time = Time.Instant(secondsSinceUnixEpoch: second)
                try Kernel.File.Times.set(access: time, modification: time, at: path.view)
            }
            try write(product.path, at: 2)
            for newer in sources {
                for source in sources { try write(source, at: source == newer ? 3 : 1) }
                #expect(product.age == .older)
            }
            for source in sources { try write(source, at: 2) }
            #expect(product.age == .current)
        }
    }

    @Test func `a product whose sources are gone is older, and one whose build names no folder is not installed`() async throws {
        try await scratch { home in
            let calls = Calls()
            let machine = calls.machine(home: home)
            let product = Setup.Product("tool", of: machine.path("package"), at: machine.path("bin/tool"))
            try machine.write("", to: product.path)
            #expect(product.age == .older)
            try machine.write("", to: machine.path("package/Package.swift"))
            var said: [String] = []
            let report = await Setup.Report.apply([Setup.Step("tool") { product.differences(on: machine) }]) { said.append($0) }
            #expect(report.left == 1)
            #expect(said.first?.hasSuffix("(is older than its sources) failed: swift build names no folder for tool") == true)
            #expect(!calls.all.contains { $0.first == "/usr/bin/install" })
        }
    }

    @Test func `a product is left for a person where swift is not installed`() async throws {
        try await scratch { home in
            let machine = Calls().machine(home: home) { _ in nil }
            let product = Setup.Product("tool", of: machine.path("package"), at: machine.path("bin/tool"))
            try machine.write("", to: machine.path("package/Package.swift"))
            #expect(product.differences(on: machine).map(\.text) == ["\(product.path) is missing and swift is not installed"])
        }
    }

    @Test func `the program that is replaced is kept beside the new one when asked`() async throws {
        try await scratch { home in
            let calls = Calls()
            let machine = calls.machine(home: home) { $0.contains("--show-bin-path") ? "/built\n" : "" }
            var product = Setup.Product("tool", of: machine.path("package"), at: machine.path("bin/tool"))
            product.isKept = true
            let kept = product
            try machine.write("", to: kept.path)
            try machine.write("", to: machine.path("package/Package.swift"))
            #expect(await Setup.Report.apply([Setup.Step("tool") { kept.differences(on: machine) }]) { _ in }.repaired == 1)
            #expect(
                calls.all.suffix(2) == [
                    ["/bin/cp", "-p", "\(kept.path)", "\(kept.path).previous"], ["/bin/mv", "-f", "\(kept.path).new", "\(kept.path)"],
                ]
            )
        }
    }
}

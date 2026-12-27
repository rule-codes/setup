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
                calls.all.suffix(2) == [
                    ["/usr/bin/install", "-m", "0755", "/built/tool", "\(product.path).new"], ["/bin/mv", "-f", "\(product.path).new", "\(product.path)"],
                ]
            )
            try machine.write("", to: product.path)
            #expect(product.age == .current)
            for _ in 0..<10_000 where product.age == .current {
                try machine.write("changed", to: machine.path("package/Sources/tool/main.swift"))
            }
            #expect(product.age == .older)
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

#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import File_System
    import Process
    import Process_Interface
    import Setup
    import Testing

    extension Allocations {
        static let machine = Setup.Machine(
            home: File.Directory("/setup-allocations"),
            backup: File.Directory("/setup-allocations/backup"),
            program: Process.Program(running: Process.Running { _ in Process.Output(status: .exited(code: 0)) }, path: [])
        )

        @Test
        func `A path below the home folder is one path`() {
            let machine = Self.machine
            let relative: File.Path = "Library/Logs/a.log"
            // CEILING: the path the result holds.
            Self.record("Setup.Machine.path(_:)", expected: 1) { Benchmark.consume(machine.path(relative)) }
        }

        @Test
        func `Keeping what does not stand there only asks for it`() {
            let machine = Self.machine
            let path: File.Path = "/setup-allocations/none"
            // CEILING: nothing is moved, so no path is made.
            Self.record("Setup.Machine.keep(_:)", expected: 0) {
                do throws(Setup.Failure) { try machine.keep(path) } catch {}
            }
        }

        @Test
        func `A clone that is missing is one difference`() {
            let machine = Self.machine
            let clone = Setup.Clone("https://example.invalid/a.git", at: "/setup-allocations/a")
            // CEILING: the path of .git, the text of the difference, its repair and the array that holds it.
            Self.record("Setup.Clone.differences(on:)", expected: 7) { Benchmark.consume(clone.differences(on: machine)) }
        }

        @Test
        func `A product whose package is missing has no difference`() {
            let machine = Self.machine
            let product = Setup.Product("a", of: "/setup-allocations/a", at: "/setup-allocations/b")
            // CEILING: the name of the manifest and its path.
            Self.record("Setup.Product.differences(on:)", expected: 2) { Benchmark.consume(product.differences(on: machine)) }
        }

        @Test
        func `An agent that is missing is one difference`() {
            let machine = Self.machine
            let agent = Setup.Agent("a", runs: ["/bin/b"], start: .always, kind: "Standard", log: "/log")
            // CEILING: the file's name and path, the domain, the list, and the difference with its repair.
            Self.record("Setup.Agent.differences(on:)", expected: 25) { Benchmark.consume(agent.differences(on: machine)) }
        }
    }
#endif

import Byte
public import File_System
public import Process
public import Process_Interface

extension Setup {
    public struct Machine: Sendable {
        public let home: File.Directory

        public let backup: File.Directory

        public let program: Process.Program

        public let builder: [Swift.String]

        public init(home: File.Directory, backup: File.Directory, program: Process.Program, builder: [Swift.String] = []) {
            self.home = home
            self.backup = backup
            self.program = program
            self.builder = builder
        }
    }
}

extension Setup.Machine {
    public func has(_ command: Swift.String) -> Swift.Bool {
        program.run(["/usr/bin/which", command]).succeeded
    }

    public func perform(_ arguments: [Swift.String], in directory: File.Path? = nil) throws(Setup.Failure) {
        let output = program.run(arguments, in: directory)
        guard output.succeeded else { throw Setup.Failure(output.said.isEmpty ? output.exit : output.tail) }
    }

    public func converse(_ arguments: [Swift.String], in directory: File.Path? = nil) throws(Setup.Failure) {
        let output = program.run(arguments, in: directory, streams: .inherit)
        guard output.succeeded else { throw Setup.Failure(output.exit) }
    }

    public func path(_ relative: File.Path) -> File.Path {
        Self.path(relative, below: home)
    }

    private static func path(_ path: File.Path, below folder: File.Directory) -> File.Path {
        #if os(Windows)
            let relative = File.Path(stringLiteral: path.string.filter { $0 != ":" })
            return File.Path.joining(folder.path.view, separator: File.Path.Component.separator, relative.view).normalized
        #else
            return .joining(folder.path.view, separator: path.isAbsolute ? nil : File.Path.Component.separator, path.view)
        #endif
    }

    public func text(at path: File.Path) -> Swift.String? {
        do throws(File.System.Read.Full.Error) {
            return Swift.String(decoding: try File(path).read.bytes().map(\.bitPattern), as: UTF8.self)
        } catch {
            return nil
        }
    }

    public func write(_ text: Swift.String, to path: File.Path) throws(Setup.Failure) {
        let bytes = text.utf8.map { Byte(bitPattern: $0) }
        do throws(File.System.Write.Atomic.Error) {
            try File.System.Write.Atomic.write(bytes.span, to: path, intermediates: .created)
        } catch {
            throw Setup.Failure("\(error)")
        }
    }

    public func keep(_ path: File.Path) throws(Setup.Failure) {
        guard File.System.Stat.exists(at: path) || File.System.Stat.isSymlink(at: path) else { return }
        let destination = Self.path(path, below: backup)
        try make(parentOf: destination)
        do throws(File.System.Move.Error) {
            try File.System.Move.move(from: path, to: destination)
        } catch {
            throw Setup.Failure("\(error)")
        }
    }

    public func make(parentOf path: File.Path) throws(Setup.Failure) {
        guard let parent = path.parent else { return }
        do throws(File.System.Create.Directory.Error) {
            try File.System.Create.Directory.create(at: parent, intermediates: .created)
        } catch {
            throw Setup.Failure("\(error)")
        }
    }

    public func entries(of path: File.Path) -> [File.Path] {
        do throws(File.Directory.Contents.Error) {
            return try File.Directory.Contents.list(at: File.Directory(path)).compactMap(\.validPath).sorted { $0.string < $1.string }
        } catch {
            return []
        }
    }
}

#if os(macOS)
    extension Setup.Preference {
        public enum Value: Equatable, Sendable {
            case bool(Swift.Bool)
            case integer(Swift.Int)
            case real(Swift.Double)
            case string(Swift.String)
            case path(Swift.String)
        }
    }

    extension Setup.Preference.Value {
        public func written(home: Swift.String) -> (type: Swift.String, text: Swift.String) {
            switch self {
            case .bool(let value): ("bool", value ? "true" : "false")
            case .integer(let value): ("int", "\(value)")
            case .real(let value): ("float", "\(value)")
            case .string(let value): ("string", value)
            case .path(let value): ("string", Self.expanded(value, home: home))
            }
        }

        public func isShown(as text: Swift.String, home: Swift.String) -> Swift.Bool {
            switch self {
            case .bool(let value): text == (value ? "1" : "0")
            case .integer(let value): text == "\(value)"
            case .real(let value): Swift.Double(text).map { Swift.abs($0 - value) < 0.000_01 } ?? false
            case .string(let value): text == value
            case .path(let value): Self.expanded(text, home: home) == Self.expanded(value, home: home)
            }
        }

        private static func expanded(_ text: Swift.String, home: Swift.String) -> Swift.String {
            text.hasPrefix("~/") ? home + text.dropFirst() : text
        }
    }
#endif

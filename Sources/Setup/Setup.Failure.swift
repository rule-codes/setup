extension Setup {
    public struct Failure: Swift.Error, Equatable, Sendable {
        public let reason: Swift.String

        public init(_ reason: Swift.String) {
            self.reason = reason
        }
    }
}

extension Setup.Failure: CustomStringConvertible {
    public var description: Swift.String { reason }
}

extension Setup.Failure: Swift.Hashable {}

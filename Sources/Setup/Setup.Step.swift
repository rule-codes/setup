extension Setup {
    public struct Step: Sendable {
        public let name: Swift.String

        public let differences: @Sendable () -> [Setup.Difference]

        public init(_ name: Swift.String, differences: @escaping @Sendable () -> [Setup.Difference]) {
            self.name = name
            self.differences = differences
        }
    }
}

extension Setup {
    public struct Difference: Sendable {
        public let text: Swift.String

        public let remedy: Remedy

        public init(_ text: Swift.String, _ remedy: Remedy) {
            self.text = text
            self.remedy = remedy
        }
    }
}

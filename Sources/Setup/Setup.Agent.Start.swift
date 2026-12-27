extension Setup.Agent {
    public enum Start: Equatable, Sendable {
        case daily(hour: Swift.Int64, minute: Swift.Int64)
        case always
    }
}

extension Setup.Agent.Start: Swift.Hashable {}

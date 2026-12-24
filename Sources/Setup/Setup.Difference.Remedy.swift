extension Setup.Difference {
    public enum Remedy: Sendable {
        case repair(@Sendable () async throws(Setup.Failure) -> Void)
        case hand
        case none
    }
}

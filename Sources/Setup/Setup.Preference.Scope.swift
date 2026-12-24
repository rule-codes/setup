#if os(macOS)
    extension Setup.Preference {
        public enum Scope: Equatable, Sendable {
            case user
            case host
        }
    }
#endif

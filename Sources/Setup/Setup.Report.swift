public import Cardinal

extension Setup {
    public struct Report: Equatable, Sendable {
        public var repaired: Cardinal = .zero

        public var left: Cardinal = .zero

        public init() {}
    }
}

extension Setup.Report {
    public static func plan(_ steps: [Setup.Step], say: (Swift.String) -> Void) -> Self {
        var report = Self()
        for step in steps {
            for difference in step.differences() {
                switch difference.remedy {
                case .repair:
                    say("would: \(difference.text)")
                    report.left = report.left.add.saturating(.one)

                case .hand:
                    say("MANUAL: \(difference.text)")
                    report.left = report.left.add.saturating(.one)

                case .none:
                    say("info: \(difference.text)")
                }
            }
        }
        return report
    }

    public static func apply(_ steps: [Setup.Step], say: (Swift.String) -> Void) async -> Self {
        var report = Self()
        for step in steps {
            for difference in step.differences() {
                switch difference.remedy {
                case .repair(let repair):
                    do throws(Setup.Failure) {
                        try await repair()
                        say("done: \(difference.text)")
                        report.repaired = report.repaired.add.saturating(.one)
                    } catch {
                        say("MANUAL: \(difference.text) failed: \(error)")
                        report.left = report.left.add.saturating(.one)
                    }

                case .hand:
                    say("MANUAL: \(difference.text)")
                    report.left = report.left.add.saturating(.one)

                case .none:
                    say("info: \(difference.text)")
                }
            }
        }
        return report
    }
}

extension Setup.Report: Swift.Hashable {}

import Setup
import Testing

@Suite struct `Setup.Report Tests` {
    @Test func `a plan and a repair say each difference, and count what they leave and repair`() async {
        let step = Setup.Step("all") {
            [
                Setup.Difference("a", .repair { () throws(Setup.Failure) in }), Setup.Difference("b", .hand), Setup.Difference("c", .none),
            ]
        }
        var said: [String] = []
        let plan = Setup.Report.plan([step]) { said.append($0) }
        #expect(plan.left == 2 && plan.repaired == 0)
        #expect(said == ["would: a", "MANUAL: b", "info: c"])
        said = []
        let report = await Setup.Report.apply([step]) { said.append($0) }
        #expect(report.left == 1 && report.repaired == 1)
        #expect(said == ["done: a", "MANUAL: b", "info: c"])
    }

    @Test func `a repair that fails is left for a person`() async {
        let step = Setup.Step("fails") { [Setup.Difference("try", .repair { () throws(Setup.Failure) in throw Setup.Failure("no") })] }
        var said: [String] = []
        let report = await Setup.Report.apply([step]) { said.append($0) }
        #expect(report.left == 1 && report.repaired == 0)
        #expect(said == ["MANUAL: try failed: no"])
    }
}

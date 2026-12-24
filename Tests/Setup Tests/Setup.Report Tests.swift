import Setup
import Testing

@Suite struct `Setup.Report Tests` {
    @Test func `a repair that fails is left for a person`() async {
        let step = Setup.Step("fails") { [Setup.Difference("try", .repair { () throws(Setup.Failure) in throw Setup.Failure("no") })] }
        var said: [String] = []
        let report = await Setup.Report.apply([step]) { said.append($0) }
        #expect(report.left == 1 && report.repaired == 0)
        #expect(said == ["MANUAL: try failed: no"])
    }
}

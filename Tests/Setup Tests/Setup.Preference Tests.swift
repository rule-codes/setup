import Setup
import Testing

@Suite struct `Setup.Preference Tests` {
    #if os(macOS)
        @Test(arguments: [
            (Setup.Preference.Value.bool(true), "1", true), (.bool(false), "1", false), (.real(1.5), "1.5", true), (.real(44), "44", true),
            (.path("~/Desktop"), "/home/a/Desktop", true), (.path("~/Desktop"), "~/Desktop", true), (.path("~/Desktop"), "~/Else", false),
            (.string(""), "", true), (.integer(2), "0", false),
        ])
        func `a preference is read as the tool prints it`(value: Setup.Preference.Value, text: String, isSame: Bool) {
            #expect(value.isShown(as: text, home: "/home/a") == isSame)
        }
    #endif
}

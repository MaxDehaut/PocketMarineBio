import Testing
@testable import SpeciesKit

@Suite struct MarkdownParserTests {
    @Test func readsEveryKindOfBlock() {
        let blocks = MarkdownParser.parse("""
        ![An octopus](images/octopus.png)

        - **Hearts:** 3
        - **Usual depth:** 0 to
          100 m

        ## Feeding
        It eats *crabs*
        and lobsters.
        - Crabs
        - **Lobsters**

        Second paragraph.
        """)

        #expect(blocks == [
            .image(description: "An octopus", path: "images/octopus.png"),
            .facts([Fact(label: "Hearts", value: "3"), Fact(label: "Usual depth", value: "0 to 100 m")]),
            .heading("Feeding"),
            .paragraph("It eats *crabs* and lobsters."),
            .list(["Crabs", "**Lobsters**"]),
            .paragraph("Second paragraph."),
        ])
    }

    @Test func readsWindowsLineEndings() {
        #expect(MarkdownParser.parse("One\r\n\r\nTwo\r\n") == [.paragraph("One"), .paragraph("Two")])
    }
}

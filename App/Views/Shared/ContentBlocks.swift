import SpeciesKit
import SwiftUI

/// Renders the blocks of a Markdown page.
struct ContentBlocks: View {
    let blocks: [ContentBlock]
    var factStyle = FactList.Style.sideBySide

    var body: some View {
        ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
            switch block {
            case let .heading(text):
                Text(markdown: text).font(.title2.bold()).accessibilityAddTraits(.isHeader)
            case let .paragraph(text):
                Text(markdown: text)
            case let .facts(facts):
                FactList(facts: facts, style: factStyle)
            case let .list(items):
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .firstTextBaseline) {
                        Text("•").accessibilityHidden(true)
                        Text(markdown: item)
                    }
                }
            case let .illustration(illustration):
                IllustrationView(illustration: illustration, maxHeight: 170)
            }
        }
    }
}

extension Text {
    /// Renders inline Markdown, such as *italics* and links. Falls back to the plain text.
    init(markdown: String) {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        self.init((try? AttributedString(markdown: markdown, options: options)) ?? AttributedString(markdown))
    }
}

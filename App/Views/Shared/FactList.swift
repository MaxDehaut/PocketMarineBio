import SpeciesKit
import SwiftUI

struct FactList: View {
    enum Style {
        /// The value beside the label, for short values.
        case sideBySide
        /// The value under the label, for full sentences.
        case stacked
    }

    let facts: [Fact]
    let style: Style

    var body: some View {
        ForEach(facts, id: \.self) { fact in
            switch style {
            case .sideBySide:
                LabeledContent {
                    Text(markdown: fact.value)
                } label: {
                    Text(markdown: fact.label)
                }
            case .stacked:
                VStack(alignment: .leading, spacing: 2) {
                    Text(markdown: fact.label).font(.headline)
                    Text(markdown: fact.value)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

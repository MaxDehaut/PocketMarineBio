import SpeciesKit
import SwiftUI

struct TopicPageView: View {
    let page: SpeciesPage

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(page.topic.title)
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                ForEach(page.facts, id: \.self) { fact in
                    LabeledContent(fact.label, value: fact.value)
                }
                ForEach(page.paragraphs, id: \.self) { Text($0) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .padding(.bottom, 48) // Keeps text clear of the page dots.
        }
    }
}

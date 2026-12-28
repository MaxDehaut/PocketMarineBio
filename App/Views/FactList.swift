import SpeciesKit
import SwiftUI

/// Facts with the value under the label, which suits full sentences.
struct FactList: View {
    let facts: [Fact]

    var body: some View {
        ForEach(facts, id: \.self) { fact in
            VStack(alignment: .leading, spacing: 2) {
                Text(fact.label).font(.headline)
                Text(fact.value)
            }
            .accessibilityElement(children: .combine)
        }
    }
}
